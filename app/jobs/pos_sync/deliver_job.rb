module PosSync
  # Delivers one outbox event to the store's POS endpoint (signed with X-Fina-Signature), or to the
  # built-in simulator when no endpoint is set. Failures retry with exponential backoff; after the
  # last attempt the event is marked dead for the admin to retry.
  class DeliverJob < ApplicationJob
    ATTEMPTS = 6

    queue_as :default
    retry_on DeliveryError, wait: :polynomially_longer, attempts: ATTEMPTS do |job, error|
      job.arguments.first.update!(status: "dead", last_error: error.message.first(500))
    end

    def perform(event)
      return unless event.pending?

      event.increment!(:attempts)
      deliver(event)
      event.update!(status: "delivered", delivered_at: Time.current, last_error: nil)
    rescue DeliveryError => error
      event.update!(last_error: error.message.first(500))
      raise
    end

    private
      def deliver(event)
        store = event.store
        return Simulator.receive(event) if store.pos_endpoint_url.blank?

        body = { id: event.id, type: event.event_type, store: store.subdomain, data: event.payload }.to_json
        uri = URI(store.pos_endpoint_url)
        request = Net::HTTP::Post.new(uri, "Content-Type" => "application/json", "X-Fina-Signature" => PosSync.sign(store.pos_secret, body))
        request.body = body
        response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 5, read_timeout: 10) { |http| http.request(request) }
        raise DeliveryError, "POS answered #{response.code}" unless response.is_a?(Net::HTTPSuccess)
      rescue SocketError, Timeout::Error, SystemCallError, OpenSSL::SSL::SSLError => error
        raise DeliveryError, error.message
      end
  end
end
