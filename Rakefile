# frozen_string_literal: true

begin
  require 'bundler/setup'
rescue LoadError
  puts 'You must `gem install bundler` and `bundle install` to run rake tasks'
end

require 'rdoc/task'

RDoc::Task.new(:rdoc) do |rdoc|
  rdoc.rdoc_dir = 'rdoc'
  rdoc.title    = 'RailsRealFavicon'
  rdoc.options << '--line-numbers'
  rdoc.rdoc_files.include('README.rdoc')
  rdoc.rdoc_files.include('lib/**/*.rb')
end

Bundler::GemHelper.install_tasks

require 'rake/testtask'

Rake::TestTask.new(:test) do |t|
  # The suite runs on the isolated harness in ci/, which does not boot the
  # legacy Rails 5 dummy app in test/dummy. Keeping "test" out of the load
  # path makes sure "require 'test_helper'" resolves to ci/test_helper.rb.
  t.libs << 'lib'
  t.libs.delete('test')
  t.libs << 'ci'
  t.pattern = 'test/**/*_test.rb'
  t.verbose = false
end

task default: :test
