source "https://rubygems.org"

# Specify your gem's dependencies in messagex.gemspec
gemspec

gem "bundler"
gem "rake", "~> 13.0"
# gem "activesupport" , "~> 7.0.7.1"
gem "activesupport" , "~> 7.2.3.1"
# gem "rack" , "~> 3.1.18"
gem "rack" , "~> 3.1.20"
gem "rexml" , "~> 3.4.2"
gem "concurrent-ruby", "~> 1.3.7"

group :test, optional: true do
  gem 'rspec'
  gem 'rubocop'
  gem "rubocop-performance"
  gem 'rubocop-rake', require: false
  gem 'rubocop-rspec', require: false
end

group :development do
#  gem 'yard', "~> 0.9.36"
  gem 'yard', "~> 0.9.42"
end
