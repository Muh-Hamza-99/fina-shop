# One-time sign-in code sent to a buyer's phone. Only an HMAC of the code is stored.
class PhoneOtp < ApplicationRecord
  LIFETIME = 5.minutes
  MAX_ATTEMPTS = 5

  belongs_to :store

  scope :pending, -> { where(verified_at: nil).where("expires_at > ?", Time.current) }

  def self.digest(code)
    OpenSSL::HMAC.hexdigest("SHA256", digest_key, code.to_s)
  end

  def self.digest_key
    @digest_key ||= Rails.application.key_generator.generate_key("phone_otp", 32)
  end

  def matches?(code)
    ActiveSupport::SecurityUtils.secure_compare(code_digest, self.class.digest(code.to_s.strip))
  end

  def attempts_exhausted? = attempts >= MAX_ATTEMPTS
end
