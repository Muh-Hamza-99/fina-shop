module PosSync
  # Stands in for Fina POS in demos: accepts outbound events (they show as delivered on the POS sync
  # page) unless "offline" is switched on, in which case it fails them so retries and the dead-letter
  # queue can be shown.
  module Simulator
    def self.receive(event)
      raise DeliveryError, "POS simulator is offline" if event.store.pos_simulator_offline?
    end
  end
end
