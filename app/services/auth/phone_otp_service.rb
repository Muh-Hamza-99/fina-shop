# Phone-only buyer sign-in for a store: request a 6-digit code, then verify it.
#
#   Auth::PhoneOtpService.request(store:, phone: "0551112222")      # => Result (error: nil | :invalid_phone | :too_soon | :too_many_requests)
#   Auth::PhoneOtpService.verify(store:, phone:, code: "123456")    # => Result with .customer, or error:
#                                                                   #    :invalid_phone | :expired | :too_many_attempts | :wrong_code
module Auth
  class PhoneOtpService
    RESEND_AFTER = 30.seconds
    MAX_PER_HOUR = 5

    # code is only set by request, for showing on screen in development (config.x.show_otp_codes).
    Result = Data.define(:phone, :customer, :error, :code) do
      def success? = error.nil?
    end

    def self.request(store:, phone:)
      phone = PhoneNumber.normalize(phone)
      return failure(phone, :invalid_phone) unless phone&.match?(PhoneNumber::E164)

      recent = store.phone_otps.where(phone: phone).where("created_at > ?", 1.hour.ago)
      return failure(phone, :too_many_requests) if recent.count >= MAX_PER_HOUR
      return failure(phone, :too_soon) if recent.where("created_at > ?", RESEND_AFTER.ago).exists?

      code = format("%06d", SecureRandom.random_number(1_000_000))
      store.phone_otps.pending.where(phone: phone).update_all(expires_at: Time.current) # only the newest code works
      store.phone_otps.create!(phone: phone, code_digest: PhoneOtp.digest(code), expires_at: PhoneOtp::LIFETIME.from_now)
      begin
        Otp.deliverer.deliver(store: store, phone: phone, code: code)
      rescue Otp::LiveDeliverer::Undeliverable
        return failure(phone, :undeliverable)
      end

      Result.new(phone: phone, customer: nil, error: nil, code: code)
    end

    def self.verify(store:, phone:, code:)
      phone = PhoneNumber.normalize(phone)
      return failure(phone, :invalid_phone) unless phone&.match?(PhoneNumber::E164)

      PhoneOtp.transaction do
        otp = store.phone_otps.pending.where(phone: phone).order(:created_at).last&.lock!
        next failure(phone, :expired) unless otp
        next failure(phone, :too_many_attempts) if otp.attempts_exhausted?

        otp.increment!(:attempts)
        next failure(phone, :wrong_code) unless otp.matches?(code)

        otp.update!(verified_at: Time.current)
        Result.new(phone: phone, customer: find_or_create_customer(store, phone), error: nil, code: nil)
      end
    end

    def self.failure(phone, error) = Result.new(phone: phone, customer: nil, error: error, code: nil)

    # The savepoint lets a concurrent sign-in that wins the insert race be found instead of failing.
    def self.find_or_create_customer(store, phone)
      store.customers.find_by(phone: phone) ||
        Customer.transaction(requires_new: true) { store.customers.create!(phone: phone) }
    rescue ActiveRecord::RecordNotUnique
      store.customers.find_by!(phone: phone)
    end
    private_class_method :failure, :find_or_create_customer
  end
end
