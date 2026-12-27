
lib = File.expand_path('../lib', __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'db_mailer_rails/version'

Gem::Specification.new do |s|
  s.name                  = 'db_mailer_rails'
  s.version               = DbMailerRails::VERSION.dup
  s.authors               = 'Alexey Degtyarev'
  s.email                 = 'alexhifer@gmail.com'

  s.required_ruby_version = '>= 2.4.2'
  s.summary               = %q{Store mail templates in the database.}
  s.description           = %q{This gem allows you to store mail templates in the database.}
  s.license               = 'MIT'
  s.homepage              = 'https://github.com/alexhifer/db_mailer_rails'

  s.metadata = {
    'source_code_uri' => 'https://github.com/alexhifer/db_mailer_rails',
    'changelog_uri'   => 'https://github.com/alexhifer/db_mailer_rails/blob/master/CHANGELOG.md',
    'bug_tracker_uri' => 'https://github.com/alexhifer/db_mailer_rails/issues'
  }

  s.files         = `git ls-files -z`.split("\x0").reject do |f|
    f.match(%r{^(test|spec|features)/})
  end
  s.bindir                = 'exe'
  s.executables           = s.files.grep(%r{^exe/}) { |f| File.basename(f) }
  s.require_paths         = ['lib']

  s.add_dependency 'actionpack', ['>= 4.2', '< 9']
  s.add_dependency 'actionmailer', ['>= 4.2', '< 9']
  s.add_dependency 'railties', ['>= 4.2', '< 9']
  s.add_dependency 'mustache', '~> 1.1'
  s.add_development_dependency 'rspec', '~> 3.9'
  s.add_development_dependency 'sqlite3', '>= 1.3.13'
end
