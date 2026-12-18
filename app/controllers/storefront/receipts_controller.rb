# Simplified tax invoice for a paid order, with the ZATCA QR code. Opened from the quotation link.
class Storefront::ReceiptsController < Storefront::BaseController
  def show
    @quote_request = Current.store.quote_requests.find_by!(public_token: params[:quote_token])
    @order = @quote_request.order
    raise ActiveRecord::RecordNotFound unless @order&.paid?

    @qr_svg = zatca_qr_svg(@order) if Current.store.vat_number.present?
  end

  private
    # rqrcode builds the SVG from our own Base64 payload, so it's safe markup.
    def zatca_qr_svg(order)
      RQRCode::QRCode.new(Zatca::QrEncoder.for_order(order))
        .as_svg(module_size: 3, use_path: true, viewbox: true, svg_attributes: { class: "size-40" }).html_safe # rubocop:disable Rails/OutputSafety
    end
end
