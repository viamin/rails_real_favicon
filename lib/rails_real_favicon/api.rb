# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

module RailsRealFavicon
  # Client of the RealFaviconGenerator API.
  class Api
    URL = 'https://realfavicongenerator.net/api/favicon'

    # Raised when the API answers with an error status or with a payload the
    # generator cannot use.
    class Error < StandardError; end

    # Raised when the request to the API times out. It inherits from
    # RuntimeError to stay compatible with the error raised by the previous
    # implementation of the generator.
    class TimeoutError < RuntimeError; end

    def initialize(timeout: 30)
      @timeout = timeout
    end

    # Sends the generation request and returns the favicon description.
    def generate(request)
      parse(post(request))
    end

    private

    def post(request)
      uri = URI.parse(URL)
      Net::HTTP.start(uri.host, uri.port,
        use_ssl: uri.scheme == 'https',
        open_timeout: @timeout,
        read_timeout: @timeout) do |http|
        post_request(http, uri, request)
      end
    rescue Net::OpenTimeout, Net::ReadTimeout
      raise TimeoutError, "Operation timed out after #{@timeout} seconds, pass a `-t` option for a longer timeout"
    end

    def post_request(http, uri, request)
      post = Net::HTTP::Post.new(uri)
      post.body = { favicon_generation: request }.to_json
      post['Content-Type'] = 'application/json'
      http.request(post)
    end

    def parse(response)
      unless response.is_a?(Net::HTTPSuccess)
        raise Error, "RealFaviconGenerator request failed with #{response.code}: #{response.body}"
      end

      favicon = favicon_from(parse_body(response))
      raise Error, "RealFaviconGenerator returned an unexpected body: #{response.body}" unless favicon

      favicon
    end

    def parse_body(response)
      JSON.parse(response.body)
    rescue JSON::ParserError
      raise Error, "RealFaviconGenerator returned an unparsable body: #{response.body}"
    end

    def favicon_from(body)
      return unless body.is_a?(Hash)

      result = body['favicon_generation_result']
      result['favicon'] if result.is_a?(Hash)
    end
  end
end
