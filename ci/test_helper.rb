# frozen_string_literal: true

require 'tmpdir'
require 'rails'
require 'rails/generators'
require 'rails/generators/test_case'
require 'minitest/autorun'
require 'rails_real_favicon'

# Exercise the generator without booting the historical Rails 5 dummy app.
Rails.application = Class.new(Rails::Application).instance
Rails.application.config.root = Dir.mktmpdir('favicon-tests')
Minitest.after_run { FileUtils.remove_entry(Rails.root.to_s) }
