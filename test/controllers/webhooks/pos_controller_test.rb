require "test_helper"

class Webhooks::PosControllerTest < ActionDispatch::IntegrationTest
  test "signed stock counts from the POS update products by their POS code" do
    store = stores(:elshohail)
    store.update!(pos_sync_enabled: true, pos_secret: "pos-secret")
    products(:mixer).update!(external_pos_sku: "POS-0042")
    body = { items: [ { sku: "POS-0042", quantity: 31 }, { sku: "NOPE", quantity: 1 } ] }.to_json

    post pos_webhook_path, params: body, headers: { "Content-Type" => "application/json", "X-Fina-Store" => store.subdomain, "X-Fina-Signature" => "sha256=bad" }
    assert_response :unauthorized

    post pos_webhook_path, params: body,
      headers: { "Content-Type" => "application/json", "X-Fina-Store" => store.subdomain, "X-Fina-Signature" => PosSync.sign("pos-secret", body) }
    assert_equal({ "updated" => [ "MX-20" ], "unknown" => [ "NOPE" ] }, response.parsed_body)
    assert_equal 31, products(:mixer).reload.stock_qty
  end
end
