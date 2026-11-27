module AdminHelper
  # Sidebar link, highlighted when the current controller is that section.
  def admin_nav_link(label, path, section:)
    active = controller_name == section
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

  STATUS_BADGE_CLASSES = { "active" => "bg-lime text-ink", "needs_review" => "bg-amber-100 text-amber-800", "draft" => "bg-mist text-muted" }.freeze

  def product_status_badge(product)
    tag.span t("admin.products.statuses.#{product.status}"),
      class: [ "inline-block rounded-full px-2.5 py-1 text-xs font-medium whitespace-nowrap", STATUS_BADGE_CLASSES[product.status] ]
  end
end
