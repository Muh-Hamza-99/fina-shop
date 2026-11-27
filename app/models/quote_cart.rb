# The buyer's quote cart for one store, kept in the session as { "product_id" => quantity }.
class QuoteCart
  MAX_QUANTITY = 100_000

  def initialize(session, store)
    @session, @store = session, store
    @key = "quote_cart_#{store.id}"
  end

  def items
    (@session[@key] ||= {}).transform_keys(&:to_i)
  end

  def count = items.size
  def empty? = items.empty?

  def add(product, quantity)
    set(product, items.fetch(product.id, 0) + quantity.to_i)
  end

  # Quantities of 0 or less remove the line.
  def set(product, quantity)
    quantity = quantity.to_i.clamp(..MAX_QUANTITY)
    cart = items
    quantity.positive? ? cart[product.id] = quantity : cart.delete(product.id)
    @session[@key] = cart.transform_keys(&:to_s)
  end

  def remove(product) = set(product, 0)

  def clear
    @session.delete(@key)
  end

  # Products still visible on the storefront, in the order they were added.
  def products
    by_id = @store.products.visible.includes(:price_tiers, images_attachments: :blob).where(id: items.keys).index_by(&:id)
    items.keys.filter_map { |id| by_id[id] }
  end

  def pricing
    quantities = items
    Wholesale::QuotePricingCalculator.call(lines: products.map { |product| { product: product, quantity: quantities[product.id] } })
  end
end
