require "net/http"

module Payments
  # JSON over HTTPS for provider APIs. Raises Payments::Http::Error on network failures and non-2xx.
  module Http
    class Error < StandardError; end

    def self.request(method, url, body: nil, headers: {}, basic_auth: nil)
      uri = URI(url)
      request = Net::HTTP.const_get(method.to_s.capitalize).new(uri, { "Content-Type" => "application/json", "Accept" => "application/json" }.merge(headers))
      request.basic_auth(*basic_auth) if basic_auth
      request.body = body.to_json if body
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 5, read_timeout: 20) { |http| http.request(request) }
      raise Error, "#{uri.host} #{response.code}: #{response.body.to_s.first(300)}" unless response.is_a?(Net::HTTPSuccess)

      JSON.parse(response.body.presence || "{}")
    rescue SocketError, Timeout::Error, SystemCallError, OpenSSL::SSL::SSLError, JSON::ParserError => error
      raise Error, error.message
    end
  end
end
