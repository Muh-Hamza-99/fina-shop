module Inventory
  # Raised by Inventory::AdjustService when a change would take stock below zero.
  class InsufficientStock < StandardError; end
end
