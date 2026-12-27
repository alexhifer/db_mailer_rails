### 0.2.0 - 2026-12-27

* enhancements
  * Added support for Rails 6.1, 7.x and 8.x.
  * Added support for Ruby 3.x and 4.x.
  * ActionMailer and ActionView are no longer loaded together with the gem.
* bug fixes
  * Inline images raised NoMethodError on Ruby 3.2+ (`File.exists?` was removed).
  * On Rails 6+ the install generator created a migration without a version and a model not inherited from ApplicationRecord.
  * `rake db_mailer_rails:sync` failed on Ruby 3.1+ if the sync file contained YAML aliases.

### 0.1.2 - 2020-04-22

* enhancements
  * Added support for Rails 6.0.x.

### 0.1.1 - 2018-01-12

* enhancements
  * Added support for Rails 4.1.x.
  * Added support for Rails 4.2.x.

### 0.1.0 - 2017-12-28

First release db_mailer_rails