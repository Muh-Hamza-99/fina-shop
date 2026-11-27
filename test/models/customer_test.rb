require "test_helper"

class CustomerTest < ActiveSupport::TestCase
  test "local and international formats of a number find the same customer" do
    store = stores(:elshohail)
    [ "0551112222", "+966 55 111 2222", "00966551112222", "966551112222" ].each do |input|
      assert_equal customers(:nakhla), store.customers.find_by(phone: input), "for #{input}"
    end
  end

  test "phone is unique within a store, but other stores can share it" do
    assert_not stores(:elshohail).customers.new(phone: "0551112222").valid?
    assert stores(:bare).customers.new(phone: "0551112222").valid?
  end

  test "rejects invalid numbers" do
    customer = stores(:elshohail).customers.new(phone: "12345")
    assert_not customer.valid?
    assert customer.errors.added?(:phone, :invalid, value: "12345")
  end
end
