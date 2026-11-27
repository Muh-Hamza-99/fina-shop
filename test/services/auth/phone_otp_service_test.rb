require "test_helper"

class Auth::PhoneOtpServiceTest < ActiveSupport::TestCase
  setup do
    Otp::TestDeliverer.deliveries.clear
    @store = stores(:elshohail)
  end

  def request_code(phone = "0559998888") = Auth::PhoneOtpService.request(store: @store, phone: phone)
  def verify(code, phone = "0559998888") = Auth::PhoneOtpService.verify(store: @store, phone: phone, code: code)

  test "a delivered code signs in, creating the customer with a normalized phone" do
    assert request_code.success?
    delivery = Otp::TestDeliverer.deliveries.sole
    assert_equal "+966559998888", delivery.phone
    assert_match(/\A\d{6}\z/, delivery.code)
    assert_not_equal delivery.code, PhoneOtp.last.code_digest, "only a digest is stored"

    result = verify(delivery.code, "+966 55 999 8888")
    assert result.success?
    assert_equal "+966559998888", result.customer.phone
    assert_equal @store, result.customer.store
    assert_equal :expired, verify(delivery.code).error, "codes work once"
  end

  test "existing customers are signed in, not duplicated" do
    request_code("0551112222")
    assert_no_difference -> { Customer.count } do
      assert_equal customers(:nakhla), verify(Otp::TestDeliverer.last_code, "0551112222").customer
    end
  end

  test "wrong codes count towards the attempt limit" do
    request_code
    PhoneOtp::MAX_ATTEMPTS.times { assert_equal :wrong_code, verify("000000").error }
    assert_equal :too_many_attempts, verify(Otp::TestDeliverer.last_code).error
  end

  test "codes expire" do
    request_code
    travel PhoneOtp::LIFETIME + 1.second do
      assert_equal :expired, verify(Otp::TestDeliverer.last_code).error
    end
  end

  test "limits how often codes can be requested" do
    assert request_code.success?
    assert_equal :too_soon, request_code.error

    travel 31.seconds do
      assert request_code.success?
      assert_equal 2, Otp::TestDeliverer.deliveries.size
    end
  end

  test "rejects invalid phone numbers" do
    assert_equal :invalid_phone, request_code("12345").error
    assert_empty Otp::TestDeliverer.deliveries
  end
end
