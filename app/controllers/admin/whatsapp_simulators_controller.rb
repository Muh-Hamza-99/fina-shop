# Demo WhatsApp phone: shows the store's WhatsApp threads and lets you reply as the buyer.
# Replies go through Whatsapp::InboundProcessor exactly like real webhooks.
class Admin::WhatsappSimulatorsController < Admin::BaseController
  def show
    messages = Current.store.whatsapp_messages
    @phones = messages.group(:phone).maximum(:created_at).sort_by { |_, at| -at.to_i }.map(&:first)
    @phone = params[:phone].presence_in(@phones) || @phones.first
    @messages = @phone ? messages.where(phone: @phone).order(:created_at, :id) : WhatsappMessage.none
    @customer = Current.store.customers.find_by(phone: @phone) if @phone
  end

  def reply
    phone = Current.store.whatsapp_messages.where(phone: params[:phone]).pick(:phone) or raise ActiveRecord::RecordNotFound
    payload = if params[:button_id].present?
      Whatsapp::SimulatedWebhook.button_reply(phone: phone, button_id: params[:button_id], title: params[:title].to_s)
    else
      Whatsapp::SimulatedWebhook.text(phone: phone, body: params[:body].to_s)
    end
    Whatsapp::InboundProcessor.call(store: Current.store, payload: payload)
    redirect_to admin_whatsapp_simulator_path(phone: phone), status: :see_other
  end
end
