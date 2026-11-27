module QuotesHelper
  QUOTE_STATUS_TONES = {
    "submitted" => :info, "viewed" => :neutral, "quoted" => :info, "revised" => :warning,
    "accepted" => :positive, "converted_to_order" => :positive, "rejected" => :neutral, "expired" => :neutral
  }.freeze

  def quote_status_badge(quote_request)
    badge t("quote_requests.statuses.#{quote_request.status}"), QUOTE_STATUS_TONES.fetch(quote_request.status)
  end
end
