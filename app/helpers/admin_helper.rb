module AdminHelper
  # Sidebar link, highlighted when the current controller is one of the section's controllers.
  def admin_nav_link(label, path, section:)
    active = Array(section).include?(controller_name)
    link_to label, path,
      class: [ "block whitespace-nowrap rounded-xl px-3.5 py-3 font-medium", active ? "bg-lime text-ink" : "text-navy-text hover:bg-white/5 hover:text-white" ],
      aria: { current: ("page" if active) }
  end

  def delete_category_confirmation(category)
    [ t("admin.categories.delete_confirm", name: category.name),
      (t("admin.categories.delete_children_warning", count: category.children.size) if category.children.any?),
      (t("admin.categories.delete_products_warning", count: category.products.size) if category.products.any?) ].compact.join("\n")
  end

  # Every category in the store, indented by depth, for selects.
  def category_select_options
    Current.store.categories.tree.flat_map(&:self_and_descendants).map { |category| [ "— " * (category.depth - 1) + category.name, category.id ] }
  end

  BADGE_TONES = { positive: "bg-lime text-ink", warning: "bg-amber-100 text-amber-800", info: "bg-indigo/10 text-indigo", neutral: "bg-mist text-muted" }.freeze
  PRODUCT_STATUS_TONES = { "active" => :positive, "needs_review" => :warning, "draft" => :neutral }.freeze

  def badge(label, tone)
    tag.span label, class: [ "inline-block rounded-full px-2.5 py-1 text-xs font-medium whitespace-nowrap", BADGE_TONES.fetch(tone) ]
  end

  def product_status_badge(product)
    badge t("admin.products.statuses.#{product.status}"), PRODUCT_STATUS_TONES.fetch(product.status)
  end
end
