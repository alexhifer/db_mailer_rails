require 'rake'
require 'tempfile'

RSpec.describe 'rake db_mailer_rails:sync' do
  let(:yaml) do
    <<-YAML
FirstDbMailer: &default
  subject: First subject
  from: Site <no-reply@example.com>
  to: User <user@example.com>
  body: Hello from file
SecondDbMailer:
  <<: *default
  subject: Second subject
    YAML
  end

  let(:sync_file) { Tempfile.new(['templates', '.yml']).tap { |f| f.write(yaml); f.close } }

  around do |example|
    previous = Rake.application
    Rake.application = Rake::Application.new
    Rake::Task.define_task(:environment)
    load File.expand_path('../../lib/tasks/db_mailer_rails.rake', __dir__)
    example.run
    Rake.application = previous
  end

  before { allow(DbMailerRails).to receive(:sync_file_path).and_return(sync_file.path) }

  def sync(*args)
    expect { Rake::Task['db_mailer_rails:sync'].invoke(*args) }.to output(/successful/).to_stdout
  end

  it 'creates templates, including ones with YAML aliases' do
    sync
    expect(DbMailerTemplate.pluck(:db_mailer_class, :subject, :body)).to match_array(
      [['FirstDbMailer', 'First subject', 'Hello from file'], ['SecondDbMailer', 'Second subject', 'Hello from file']]
    )
  end

  it 'removes templates that are not in the file' do
    create(:db_mailer_template)
    sync
    expect(DbMailerTemplate.where(db_mailer_class: 'TestCaseDbMailer')).to be_empty
  end

  it 'overwrites existing templates only with force' do
    template = create(:db_mailer_template, db_mailer_class: 'FirstDbMailer', subject: 'Edited by user')
    sync
    expect(template.reload.subject).to eq('Edited by user')
    Rake::Task['db_mailer_rails:sync'].reenable
    sync(true)
    expect(template.reload.subject).to eq('First subject')
  end
end
