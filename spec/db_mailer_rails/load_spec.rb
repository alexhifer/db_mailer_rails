require 'open3'
require 'rbconfig'

RSpec.describe 'loading of the gem' do
  # A separate process is needed: here ActionMailer and ActionView are already loaded
  def run_ruby(code)
    lib = File.expand_path('../../lib', __dir__)
    output, status = Open3.capture2e(RbConfig.ruby, '-W0', '-I', lib, '-e', code)
    raise output unless status.success?
    output.strip
  end

  it 'does not load ActionMailer::Base and ActionView::Base' do
    output = run_ruby(<<-CODE)
      require 'logger'
      require 'action_mailer'
      require 'action_view'
      loaded = []
      ActiveSupport.on_load(:action_mailer) { loaded << :action_mailer }
      ActiveSupport.on_load(:action_view) { loaded << :action_view }
      require 'db_mailer_rails'
      print loaded.inspect
    CODE
    expect(output).to eq('[]')
  end

  it 'adds the helper to views' do
    expect(ActionView::Base.include?(DbMailerRails::Helper)).to be(true)
  end
end
