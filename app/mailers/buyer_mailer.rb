# Emails to buyers who added an email address, alongside WhatsApp: the quotation (PDF attached)
# and the paid order's tax invoice. Bilingual, Arabic first.
class BuyerMailer < ApplicationMailer
  layout "buyer_mailer"

  def quote_ready
    @quote_request = params[:quote_request]
    @store = @quote_request.store
    @link = storefront_quote_url(@quote_request.public_token, **store_url_options)
    attach_pdf("#{@quote_request.reference_code}.pdf", @link)
    mail to: @quote_request.customer.email, from: sender, reply_to: @store.email,
      subject: "#{t(".subject", locale: :ar, reference: @quote_request.reference_code)} · #{t(".subject", locale: :en, reference: @quote_request.reference_code)}"
  end

  def order_receipt
    @order = params[:order]
    @store = @order.store
    @link = storefront_quote_receipt_url(@order.quote_request.public_token, **store_url_options)
    attach_pdf("#{@order.number}.pdf", @link)
    mail to: @order.customer.email, from: sender, reply_to: @store.email,
      subject: "#{t(".subject", locale: :ar, number: @order.number)} · #{t(".subject", locale: :en, number: @order.number)}"
  end

  private
    def sender = email_address_with_name(Rails.configuration.x.mail_from, @store.name(:ar))

    def store_url_options
      defaults = Rails.configuration.action_mailer.default_url_options || {}
      { host: Hosts.store_host(@store), protocol: defaults[:protocol], port: defaults[:port] }.compact
    end

    def attach_pdf(filename, url)
      pdf = Pdf.render(url)
      attachments[filename] = { mime_type: "application/pdf", content: pdf } if pdf
    end
end
