![DbMailerRails Logo](https://raw.github.com/alexhifer/db_mailer_rails/master/db_mailer_rails.png)

![Gem Version](https://badge.fury.io/rb/db_mailer_rails.svg)
![Build Status](https://github.com/alexhifer/db_mailer_rails/actions/workflows/ci.yml/badge.svg?branch=master)

This gem allows you to store email templates in the database.

db_mailer_rails works with **Rails 4.2 - 8.x** and **Ruby >= 2.4.2**. CI runs the tests on Rails 5.0 - 8.1.

Features:

* Emails are sent with ActionMailer::MessageDelivery (the `deliver_now` and `deliver_later` methods)
* Mustache is used for variables and logic in email templates
* Templates are added to the database from a configuration file (*config/db_mailer_templates.yml*) with a rake task (`rake db_mailer_rails:sync`)
* An existing project that already sends emails needs only minimal changes

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'db_mailer_rails'
```

And then execute:

    $ bundle install

Next, run the generator:

    $ rails g db_mailer_rails:install

Then run the generated migration:

    $ rake db:migrate

Finally, sync the configuration file (*config/db_mailer_templates.yml*) with the database:

    $ rake db_mailer_rails:sync

## Usage

##### Sending an email

```ruby
app = Struct.new(:name).new('YourApp')
HelloWorldDbMailer.build(app).deliver_now
```

**HelloWorldDbMailer** is a subclass of `DbMailerRails::Base`, which finds and renders the template. All db_mailers must inherit from `DbMailerRails::Base` and are stored in the *app/db_mailers* folder.

##### Creating a db_mailer

1. Create *app/db_mailers/test_db_mailer.rb* with the following content:
    ```ruby
    class TestDbMailer < DbMailerRails::Base
      def fields
        super.merge(current_year: 'Current year')
      end

      def current_year
        Time.current.year
      end
    end
    ```

2. Add the following lines to *config/db_mailer_templates.yml*:
    ```yaml
    TestDbMailer:
      subject: This is a test email
      from: Site <no-reply@example.com>
      to: User <user@example.com>
      body: 'Hello, User! The current year is {{current_year}}'
    ```

3. Run the task:

        $ rake db_mailer_rails:sync

4. Use the db_mailer in your project:

    ```ruby
    TestDbMailer.build.deliver_now
    ```

##### Passing several attributes to a db_mailer

```ruby
class TestDbMailer < DbMailerRails::Base
  attr_accessor :auth_token

  delegate :name, :email, to: :object, prefix: :user

  def build(object, **args)
    self.auth_token = args[:auth_token]
    super
  end

  def fields
    super.merge(
      user_name: 'User name',
      user_email: 'User email',
      auth_token: 'Auth token'
    )
  end
end
```

Sending an email with several attributes:

```ruby
TestDbMailer.build(current_user, auth_token: 'qwerty123').deliver_now
```

**current_user** is an instance of the User model with the *name* and *email* attributes.

##### Layout

The default layout is *app/views/layouts/mailer.html.erb*.

To use another layout, override the `layout` method in your db_mailer:

```ruby
def layout
  'custom_mail_layout'
end
```

##### Building a template editor

If users can edit templates in your application, show them the available variables with the `db_mailer_rails_fields_render` helper:

```ruby
db_mailer_rails_fields_render(template)
```

**template** is an instance of DbMailerTemplate.

The helper renders:

```html
  <ul class="db_mailer__fields">
    <li class="db_mailer__field"><span class="db_mailer__field_name">{{user_name}}</span> - User name</li>
    <li class="db_mailer__field"><span class="db_mailer__field_name">{{user_email}}</span> - User email</li>
  </ul>
```

## Development

After checking out the repo, run `bundle` to install dependencies. Then, run `rake spec` to run the tests.

To run the tests with another version of Rails, choose a file from the *gemfiles* folder:

    $ BUNDLE_GEMFILE=gemfiles/Gemfile.rails-7.2-stable bundle install
    $ BUNDLE_GEMFILE=gemfiles/Gemfile.rails-7.2-stable bundle exec rspec

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/alexhifer/db_mailer_rails. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [Contributor Covenant](http://contributor-covenant.org) code of conduct.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the **db_mailer_rails** project’s codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/alexhifer/db_mailer_rails/blob/master/CODE_OF_CONDUCT.md).
