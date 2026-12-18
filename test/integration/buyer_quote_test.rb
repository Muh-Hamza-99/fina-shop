require "test_helper"

class BuyerQuoteTest < ActionDispatch::IntegrationTest
  setup do
    host! Hosts.store_host(stores(:elshohail))
    @quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), params: {
      items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } }, valid_until: 7.days.from_now.to_date.to_s
    })
  end

  test "the secret link shows the quotation without signing in, and the buyer can accept" do
    get storefront_quote_path(@quote.public_token, locale: "en")
    assert_select "#quote_total", Halalas.format(2_898_000, locale: :en)

    post accept_storefront_quote_path(@quote.public_token)
    assert_redirected_to storefront_quote_path(@quote.public_token)
    assert @quote.reload.accepted?
    assert_equal "buyer", @quote.events.last.actor_type
  end

  test "the buyer can reject with a reason or ask for changes" do
    post revise_storefront_quote_path(@quote.public_token), params: { note: "Can you do 4,000?" }
    assert @quote.reload.revised?

    Quotes::TransitionService.call(@quote, :quote, actor: "merchant")
    post reject_storefront_quote_path(@quote.public_token), params: { reason: "Too expensive" }
    assert_equal [ "rejected", "Too expensive" ], [ @quote.reload.status, @quote.rejection_reason ]
  end

  test "expired or already answered quotations can't be accepted" do
    travel 8.days do
      post accept_storefront_quote_path(@quote.public_token)
      assert @quote.reload.quoted?
      assert_equal I18n.t("storefront.quotes.not_available", locale: :ar), flash[:alert]
    end
  end

  test "tokens only work on their own store" do
    host! Hosts.store_host(stores(:bare))
    get storefront_quote_path(@quote.public_token)
    assert_response :not_found
  end
end
