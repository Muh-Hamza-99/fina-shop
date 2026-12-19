module PosSync
  # Queues an event for the store's POS (when sync is on). Events are written to the outbox first,
  # after the change that caused them commits, so a POS outage never blocks a sale.
  #
  #   PosSync::EventPublisher.publish(store, "inventory.adjusted", sku: "MX-20", quantity: 38)
  module EventPublisher
    def self.publish(store, event_type, **payload)
      return unless store.pos_sync_enabled? && PlanPolicy.new(store).pos_sync?

      ActiveRecord.after_all_transactions_commit do
        event = store.pos_sync_events.create!(event_type: event_type, payload: payload.merge(occurred_at: Time.current.iso8601))
        DeliverJob.perform_later(event)
      end
    end
  end
end
