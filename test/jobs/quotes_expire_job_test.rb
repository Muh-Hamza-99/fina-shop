require "test_helper"

class Quotes::ExpireJobTest < ActiveJob::TestCase
  test "expires quoted requests past their validity, and nothing else" do
    expired = quote_requests(:nakhla_mixers)
    expired.update_columns(status: "quoted", expires_at: 1.hour.ago)
    still_valid = stores(:elshohail).quote_requests.create!(customer: customers(:nakhla), status: "quoted", expires_at: 1.day.from_now)
    not_quoted = stores(:elshohail).quote_requests.create!(customer: customers(:nakhla), expires_at: 1.hour.ago)

    Quotes::ExpireJob.perform_now

    assert expired.reload.expired?
    assert_equal %w[system expire], [ expired.events.last.actor_type, expired.events.last.action ]
    assert still_valid.reload.quoted?
    assert not_quoted.reload.submitted?
  end
end
