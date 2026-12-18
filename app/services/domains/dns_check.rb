require "resolv"

module Domains
  # Checks whether a merchant's domain points at us: a CNAME to the target, or (for root domains
  # using ALIAS/ANAME/flattening) the same A records as the target.
  class DnsCheck
    def self.call(domain) = new.call(domain)

    # Returns :connected, :not_pointed or :not_found.
    def call(domain)
      Resolv::DNS.open do |dns|
        dns.timeouts = 3
        cname = dns.getresources(domain, Resolv::DNS::Resource::IN::CNAME).first&.name&.to_s
        return :connected if cname&.delete_suffix(".") == target

        addresses = dns.getresources(domain, Resolv::DNS::Resource::IN::A).map { |record| record.address.to_s }
        return :not_found if addresses.empty? && cname.nil?

        target_addresses = dns.getresources(target, Resolv::DNS::Resource::IN::A).map { |record| record.address.to_s }
        target_addresses.any? && (addresses - target_addresses).empty? && addresses.any? ? :connected : :not_pointed
      end
    end

    private
      def target = Rails.configuration.x.custom_domain_target
  end
end
