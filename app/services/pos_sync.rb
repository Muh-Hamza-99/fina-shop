# Two-way sync with Fina POS (see PosSync::EventPublisher, PosSync::DeliverJob, PosSync::StockUpdate).
module PosSync
  class DeliveryError < StandardError; end

  def self.sign(secret, body) = "sha256=#{OpenSSL::HMAC.hexdigest("SHA256", secret.to_s, body)}"
end
