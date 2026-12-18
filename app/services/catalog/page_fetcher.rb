require "resolv"

module Catalog
  # Fetches a public web page as plain text for AI extraction. Only http(s) to public addresses
  # (checked on every redirect and pinned to the checked IP), so merchants can't reach internal hosts.
  class PageFetcher
    class Error < StandardError; end

    MAX_BYTES = 3.megabytes
    MAX_CHARS = 300_000
    MAX_REDIRECTS = 3

    def self.call(url) = new.call(url)

    def call(url, redirects = 0)
      uri = URI.parse(url.to_s.strip)
      raise Error, "Only http and https links are supported" unless uri.is_a?(URI::HTTP) && uri.host.present?

      response = request(uri, public_address(uri.host))
      case response
      when Net::HTTPRedirection
        raise Error, "Too many redirects" if redirects >= MAX_REDIRECTS
        call(URI.join(uri, response["location"]).to_s, redirects + 1)
      when Net::HTTPSuccess
        text = to_text(response.body.to_s)
        raise Error, "The page is too large to import; paste the product list instead" if text.length > MAX_CHARS
        text
      else
        raise Error, "The page returned #{response.code}"
      end
    rescue URI::InvalidURIError, SocketError, Timeout::Error, SystemCallError, OpenSSL::SSL::SSLError => error
      raise Error, error.message
    end

    private
      def public_address(host)
        addresses = Resolv.getaddresses(host).map { |address| IPAddr.new(address) }
        raise Error, "Couldn't find #{host}" if addresses.empty?
        raise Error, "That address isn't public" if addresses.any? { |ip| ip.private? || ip.loopback? || ip.link_local? || ip.to_i.zero? }
        addresses.first.to_s
      end

      def request(uri, ip)
        http = Net::HTTP.new(uri.host, uri.port)
        http.ipaddr = ip
        http.use_ssl = uri.scheme == "https"
        http.open_timeout = http.read_timeout = 10
        http.start do
          http.request(Net::HTTP::Get.new(uri, "User-Agent" => "FinaShopBot/1.0", "Accept" => "text/html")) do |response|
            body = +""
            response.read_body do |chunk|
              body << chunk
              raise Error, "The page is too large to import" if body.bytesize > MAX_BYTES
            end
            response.instance_variable_set(:@body, body)
          end
        end
      end

      def to_text(html)
        document = Nokogiri::HTML(html)
        document.css("script, style, noscript, svg, iframe").remove
        document.css("br, p, div, li, tr, h1, h2, h3, h4, td, th").each { |node| node.add_next_sibling("\n") }
        document.text.gsub(/[ \t ]+/, " ").gsub(/\n\s*\n+/, "\n").strip
      end
  end
end
