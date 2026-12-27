RSpec.describe 'mail delivery' do
  # Ruby 3.2 changed the delegation of keyword arguments, Rails before 7.0 was not adapted to it
  rails_loses_keywords = Rails::VERSION::MAJOR < 7 && Gem::Version.new(RUBY_VERSION) >= Gem::Version.new('3.2')
  keywords = { skip: ('mailers with keyword arguments do not work in Rails < 7 on Ruby 3.2+' if rails_loses_keywords) }

  before do
    create(:db_mailer_template, db_mailer_class: 'HelloWorld2DbMailer', body: 'Token: {{auth_token}}')
  end

  let(:user) { Struct.new(:name, :email).new('User', 'user@example.com') }
  let(:mail) { HelloWorld2DbMailer.build(user, auth_token: 'qwerty123') }

  it 'passes keyword arguments to build', keywords do
    expect(mail.to).to eq(['user@example.com'])
    expect(mail.html_part ? mail.html_part.body.to_s : mail.body.encoded).to include('Token: qwerty123')
  end

  it 'renders the layout', keywords do
    allow_any_instance_of(HelloWorld2DbMailer).to receive(:layout_by_environment).and_return('mailer_with_default_image')
    expect(mail.body.encoded).to include('<table').and include('cid:').and include('Token: qwerty123')
  end

  it 'attaches images without changes', keywords do
    image = Rails.root.join('app', 'assets', 'images', 'logo.png')
    expect(mail.attachments['logo.png'].decoded).to eq(File.binread(image))
  end

  it 'delivers later' do
    previous = ActiveJob::Base.queue_adapter
    ActiveJob::Base.queue_adapter = :inline
    create(:db_mailer_template, db_mailer_class: 'PlainDbMailer', to: 'user@example.com', subject: 'Plain', body: 'Hello')
    stub_const('PlainDbMailer', Class.new(DbMailerRails::Base) { def self.name; 'PlainDbMailer'; end })
    expect { PlainDbMailer.build.deliver_later }.to change { ActionMailer::Base.deliveries.count }.by(1)
    ActiveJob::Base.queue_adapter = previous
  end
end
