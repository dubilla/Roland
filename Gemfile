source 'https://rubygems.org'
ruby '2.7.8'

# Bundle edge Rails instead: gem 'rails', github: 'rails/rails'
gem 'rails', '~> 4.2.11'
# Use SCSS for stylesheets
gem 'sass-rails', '~> 5.0'
# Use Uglifier as compressor for JavaScript assets
gem 'uglifier', '>= 1.3.0'
# Use CoffeeScript for .coffee assets and views
gem 'coffee-rails', '~> 4.1.0'
# See https://github.com/rails/execjs#readme for more supported runtimes
# gem 'therubyracer', platforms: :ruby

# Use jquery as the JavaScript library
gem 'jquery-rails'
# Turbolinks makes following links in your web application faster. Read more: https://github.com/rails/turbolinks
gem 'turbolinks'
# Build JSON APIs with ease. Read more: https://github.com/rails/jbuilder
gem 'jbuilder', '~> 2.0'

# Use ActiveModel has_secure_password
# gem 'bcrypt', '~> 3.1.7'

# Use Unicorn as the app server
# gem 'unicorn'

# Use Capistrano for deployment
# gem 'capistrano-rails', group: :development

gem 'pg', '~> 0.2'
gem 'devise'
gem 'ancestry'
gem 'httparty'
gem 'rails_12factor'
gem 'trestle'

group :development, :test do
  # Call 'byebug' anywhere in the code to stop execution and get a debugger console
  gem 'byebug', '~> 11.1'
  gem 'rspec-rails'
  gem 'pry'
  gem 'pry-nav'
  gem 'guard-rspec', require: false
end

group :development do
  # Access an IRB console on exception pages or by using <%= console %> in views
  gem 'web-console', '~> 2.0'

  # Spring speeds up development by keeping your application running in the background. Read more: https://github.com/rails/spring
  gem 'spring', '~> 2.1'
end

group :test do
  gem 'capybara', '~> 2.18'
  gem 'poltergeist'
  gem 'factory_bot', '~> 4.8'
  gem 'capybara-screenshot'
end

# Rails 4.2 calls BigDecimal.new, which bigdecimal 2.0 removed.
gem 'bigdecimal', '~> 1.4.4'
# Newer json releases reject the quirks_mode option ActiveSupport 4.2 passes to JSON.parse.
gem 'json', '~> 2.7.0'
# Newer ffi releases ship arm64 builds that require Ruby 3.0; Bundler 1.17 picks them anyway.
gem 'ffi', '~> 1.15.5'
