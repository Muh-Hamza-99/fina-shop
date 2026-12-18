module QuotesHelper
  QUOTE_STATUS_TONES = {
    "submitted" => :info, "viewed" => :neutral, "quoted" => :info, "revised" => :warning,
    "accepted" => :positive, "converted_to_order" => :positive, "rejected" => :neutral, "expired" => :neutral
  }.freeze

  def quote_status_badge(quote_request)
    badge t("quote_requests.statuses.#{quote_request.status}"), QUOTE_STATUS_TONES.fetch(quote_request.status)
  end

  def quote_event_label(event)
    t("quote_requests.events.#{event.action}", default: event.action.humanize)
  end

  # Messages for Quotes::SendQuoteService error codes.
  def quote_error_message(error)
    {
      invalid_quantity: t("admin.quotes.errors.invalid_quantity"), price_required: t("admin.quotes.errors.price_required"),
      invalid_amount: t("admin.quotes.errors.invalid_amount"), must_be_future: t("admin.quotes.errors.must_be_future"),
      invalid_date: t("admin.quotes.errors.invalid_date"), not_editable: t("admin.quotes.errors.not_editable")
    }.fetch(error)
  end
end
