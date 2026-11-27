# Bulk stock and MOQ editor. Only rows whose values changed are saved; stock goes
# through Inventory::AdjustService as a manual count, and each row fails on its own.
class Admin::InventoriesController < Admin::BaseController
  FIELDS = %i[ stock_qty min_order_qty stock_qty_was min_order_qty_was ].freeze

  def show
    @products = filtered_products
    @row_errors = {}
  end

  def update
    rows = row_params
    products = Current.store.products.where(id: rows.keys).index_by { |product| product.id.to_s }
    @row_errors = {}
    updated = 0

    rows.each do |id, row|
      next unless (product = products[id])

      errors = update_row(product, row)
      errors.any? ? @row_errors[product.id] = errors : (updated += 1 if changed?(row))
    end

    if @row_errors.empty?
      redirect_to admin_inventory_path(params.permit(:q, :category_id)), notice: t(".updated", count: updated)
    else
      @products = filtered_products
      @submitted = rows
      flash.now[:alert] = t(".some_failed", count: @row_errors.size)
      render :show, status: :unprocessable_entity
    end
  end

  private
    def filtered_products
      products = Current.store.products.includes(:category, images_attachments: :blob).order(:name_ar)
      products = products.search(params[:q]) if params[:q].present?
      products = products.where(category_id: params[:category_id]) if params[:category_id].present?
      products
    end

    def row_params
      rows = params.fetch(:products, {})
      rows.permit(rows.keys.index_with { FIELDS }).to_h
    end

    def changed?(row)
      row[:stock_qty] != row[:stock_qty_was] || row[:min_order_qty] != row[:min_order_qty_was]
    end

    # Returns error messages for the row (empty when saved or unchanged).
    def update_row(product, row)
      errors = []

      if row[:stock_qty] != row[:stock_qty_was]
        stock = Integer(row[:stock_qty], exception: false)
        if stock.nil? || stock.negative?
          errors << t("admin.inventories.update.invalid_stock")
        else
          Inventory::AdjustService.call(product: product, set_to: stock, reason: "manual_count", user: Current.user)
        end
      end

      if row[:min_order_qty] != row[:min_order_qty_was] && !product.update(min_order_qty: row[:min_order_qty])
        errors.concat(product.errors.messages_for(:min_order_qty).presence || product.errors.full_messages)
      end

      errors
    end
end
