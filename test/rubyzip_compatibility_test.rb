# frozen_string_literal: true

require 'test_helper'
require 'generators/favicon_generator'

class RubyzipCompatibilityTest < ActiveSupport::TestCase
  test 'dependency permits patched rubyzip 3.x and rejects vulnerable versions' do
    specification = Gem::Specification.load(File.expand_path('../rails_real_favicon.gemspec', __dir__))
    requirement = specification.dependencies.find { |dependency| dependency.name == 'rubyzip' }.requirement

    %w[1.3.0 2.4.1 3.3.9 4.0.0].each do |version|
      assert_not requirement.satisfied_by?(Gem::Version.new(version)), "rubyzip #{version} must not be allowed"
    end
    %w[3.4.0 3.7.1].each do |version|
      assert requirement.satisfied_by?(Gem::Version.new(version)), "rubyzip #{version} must be allowed"
    end
  end

  test 'extracts nested favicon assets with the patched rubyzip API' do
    Dir.mktmpdir do |directory|
      archive = File.join(directory, 'favicon.zip')
      output = File.join(directory, 'output')
      content = "\x00\x01\xFF".b
      Zip::File.open(archive, create: true) do |zip|
        zip.get_output_stream('nested/favicon.ico') { |file| file.write(content) }
      end

      FaviconGenerator.new.send(:extract_zip, archive, output)

      assert_equal content, File.binread(File.join(output, 'nested/favicon.ico'))
    end
  end

  test 'keeps an existing output file when extracting again' do
    Dir.mktmpdir do |directory|
      archive = File.join(directory, 'favicon.zip')
      output = File.join(directory, 'output')
      FileUtils.mkdir_p(output)
      File.write(File.join(output, 'favicon.ico'), 'existing')
      Zip::File.open(archive, create: true) do |zip|
        zip.get_output_stream('favicon.ico') { |file| file.write('replacement') }
      end

      FaviconGenerator.new.send(:extract_zip, archive, output)

      assert_equal 'existing', File.read(File.join(output, 'favicon.ico'))
    end
  end
end
