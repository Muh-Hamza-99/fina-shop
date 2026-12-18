module Whatsapp
  # Refreshes the admin WhatsApp simulator when a message is sent or received.
  class Broadcaster
    def self.changed(message)
      ActiveRecord.after_all_transactions_commit { Turbo::StreamsChannel.broadcast_refresh_to(message.store, :whatsapp) }
    end
  end
end
