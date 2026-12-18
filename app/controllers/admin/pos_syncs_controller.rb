# Fina POS sync: settings, the event log (outbox + dead letters) and the demo simulator.
class Admin::PosSyncsController < Admin::BaseController
  def show
    @store = Current.store
    @events = @store.pos_sync_events.order(created_at: :desc).limit(50)
    @dead_count = @store.pos_sync_events.dead.count
  end

  def update
    @store = Current.store
    @store.assign_attributes(params.expect(store: %i[pos_sync_enabled pos_endpoint_url pos_simulator_offline]))
    @store.pos_secret ||= Store.generate_unique_secure_token
    if @store.save
      redirect_to admin_pos_sync_path, notice: t(".saved")
    else
      @events = @store.pos_sync_events.order(created_at: :desc).limit(50)
      @dead_count = @store.pos_sync_events.dead.count
      render :show, status: :unprocessable_entity
    end
  end

  # Simulator: the POS reports a stock count, through the same code as the real webhook.
  def stock_count
    updated, unknown = PosSync::StockUpdate.call(Current.store, { "items" => [ { "sku" => params[:sku], "quantity" => params[:quantity] } ] })
    if updated.any?
      redirect_to admin_pos_sync_path, notice: t(".updated", sku: updated.first, quantity: params[:quantity])
    else
      redirect_to admin_pos_sync_path, alert: t(".unknown", sku: unknown.first.presence || "—")
    end
  end

  def retry_dead
    events = Current.store.pos_sync_events.dead
    count = events.count
    events.find_each do |event|
      event.update!(status: "pending", attempts: 0, last_error: nil)
      PosSync::DeliverJob.perform_later(event)
    end
    redirect_to admin_pos_sync_path, notice: t(".retrying", count: count)
  end
end
