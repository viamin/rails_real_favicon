# frozen_string_literal: true

require 'test_helper'
require 'generators/favicon_generator'

class FaviconGeneratorApiTest < ActiveSupport::TestCase
  test 'raises a descriptive error when the API answers with an error status' do
    response = http_response(Net::HTTPBadRequest, '400', 'Bad Request', '{"error":"invalid api_key"}')

    error = assert_raises(RailsRealFavicon::Api::Error) { generate_favicon_with(response) }

    assert_includes error.message, '400'
    assert_includes error.message, 'invalid api_key'
  end

  test 'raises a descriptive error when the API answers with an unparsable body' do
    response = http_response(Net::HTTPOK, '200', 'OK', '<html>gateway error</html>')

    error = assert_raises(RailsRealFavicon::Api::Error) { generate_favicon_with(response) }

    assert_includes error.message, 'gateway error'
  end

  test 'raises a descriptive error when the API answers with an unexpected payload' do
    response = http_response(Net::HTTPOK, '200', 'OK', '{"favicon_generation_result":{}}')

    error = assert_raises(RailsRealFavicon::Api::Error) { generate_favicon_with(response) }

    assert_includes error.message, 'unexpected body'
  end

  test 'raises a timeout error when the API does not answer in time' do
    error = assert_raises(RailsRealFavicon::Api::TimeoutError) { generate_favicon_with_timeout }

    assert_includes error.message, 'Operation timed out'
  end

  private

  def generate_favicon_with(response)
    with_favicon_configuration do
      stub_http_request(->(_post) { response }) { FaviconGenerator.new.generate_favicon }
    end
  end

  def generate_favicon_with_timeout
    with_favicon_configuration do
      stub_http_request(->(_post) { raise Net::ReadTimeout }) { FaviconGenerator.new.generate_favicon }
    end
  end

  def with_favicon_configuration(&block)
    Dir.mktmpdir do |directory|
      Dir.chdir(directory) do
        FileUtils.mkdir_p('config')
        File.write('config/favicon.json', JSON.generate('master_picture' => 'master.png'))
        File.binwrite('master.png', 'png')

        block.call
      end
    end
  end

  def stub_http_request(handler, &block)
    http = Object.new
    http.define_singleton_method(:request, &handler)

    with_stubbed_method(Net::HTTP, :start, ->(*_args, **_options, &start_block) { start_block.call(http) }) do
      block.call
    end
  end

  def with_stubbed_method(object, method, replacement)
    original = object.method(method)
    object.define_singleton_method(method, &replacement)
    yield
  ensure
    object.define_singleton_method(method, original)
  end

  def http_response(klass, code, message, body)
    response = klass.new('1.1', code, message)
    # A response built by hand has no socket behind it: mark the body as read
    # so that reading it does not try to reach the network.
    response.instance_variable_set(:@body, body)
    response.instance_variable_set(:@read, true)
    response
  end
end
