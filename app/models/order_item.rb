class OrderItem < ApplicationRecord
  belongs_to :order, inverse_of: :items
  belongs_to :product, optional: true

  def name(locale = I18n.locale)
    (locale.to_sym == :en && name_en_snapshot.presence) || name_ar_snapshot
  end
end
