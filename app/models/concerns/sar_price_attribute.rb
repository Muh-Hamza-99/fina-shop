# Adds a SAR text attribute for an integer *_halalas column, for admin forms:
#
#   sar_price_attribute :base_price   # base_price = "1,250.50" sets base_price_halalas = 125_050
module SarPriceAttribute
  extend ActiveSupport::Concern

  class_methods do
    def sar_price_attribute(name)
      column = :"#{name}_halalas"

      define_method(name) do
        input = instance_variable_get(:"@#{name}_input")
        halalas = self[column]
        input || (halalas && format("%.2f", halalas / 100r))
      end

      define_method(:"#{name}=") do |value|
        instance_variable_set(:"@#{name}_input", value)
        instance_variable_set(:"@#{name}_invalid", false)
        self[column] = value.blank? ? nil : Halalas.from_sar(value)
      rescue ArgumentError
        instance_variable_set(:"@#{name}_invalid", true)
      end

      validate { errors.add(name, :invalid) if instance_variable_get(:"@#{name}_invalid") }
    end
  end
end
