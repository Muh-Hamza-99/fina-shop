require "test_helper"

class Zatca::QrEncoderTest < ActiveSupport::TestCase
  test "matches ZATCA's published sample" do
    qr = Zatca::QrEncoder.call(seller_name: "Bobs Records", vat_number: "310122393500003",
      timestamp: Time.utc(2022, 4, 25, 15, 30), total_halalas: 100_000, vat_halalas: 15_000)

    assert_equal "AQxCb2JzIFJlY29yZHMCDzMxMDEyMjM5MzUwMDAwMwMUMjAyMi0wNC0yNVQxNTozMDowMFoEBzEwMDAuMDAFBjE1MC4wMA==", qr
  end

  test "round-trips Arabic seller names" do
    qr = Zatca::QrEncoder.call(seller_name: "الشهيل للمعدات التجارية", vat_number: "300000000000003",
      timestamp: Time.utc(2026, 12, 1, 9), total_halalas: 2_898_000, vat_halalas: 378_000)

    assert_equal({ 1 => "الشهيل للمعدات التجارية", 2 => "300000000000003", 3 => "2026-12-01T09:00:00Z", 4 => "28980.00", 5 => "3780.00" },
      Zatca::QrEncoder.decode(qr))
  end
end
