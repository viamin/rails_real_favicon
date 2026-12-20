# frozen_string_literal: true

require 'test_helper'

class WebAppManifestInitializerTest < ActiveSupport::TestCase
  INITIALIZER = File.expand_path('../../lib/generators/web_app_manifest_initializer.txt', __dir__)

  test 'the generated initializer is inert on applications without an asset pipeline' do
    assert_includes File.read(INITIALIZER), 'if defined?(Sprockets)'

    # Any exception raised while loading the initializer fails this test.
    load INITIALIZER
  end

  test 'the generated initializer leaves the assets configuration alone without Sprockets' do
    assert_not defined?(Sprockets), 'this test requires an environment without Sprockets'

    configuration = Object.new
    configuration.define_singleton_method(:assets) do
      raise 'the assets configuration must not be used without Sprockets'
    end

    application = Object.new
    application.define_singleton_method(:config) { configuration }

    original_application = Rails.application
    Rails.application = application
    begin
      # Any exception raised while loading the initializer fails this test.
      load INITIALIZER
    ensure
      Rails.application = original_application
    end
  end
end
