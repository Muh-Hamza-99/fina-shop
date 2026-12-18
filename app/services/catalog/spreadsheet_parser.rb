module Catalog
  # Reads a CSV or Excel catalog into rows of normalized fields. Headers may be English or Arabic.
  module SpreadsheetParser
    HEADERS = {
      "sku" => %w[sku code product_code رمز_المنتج الرمز],
      "name_ar" => %w[name_ar arabic_name product_name_arabic اسم_المنتج_عربي اسم_المنتج الاسم],
      "name_en" => %w[name_en english_name product_name_english name اسم_المنتج_إنجليزي],
      "description_ar" => %w[description_ar arabic_description الوصف_عربي الوصف],
      "description_en" => %w[description_en english_description description الوصف_إنجليزي],
      "price" => %w[price unit_price price_sar السعر سعر_الوحدة],
      "min_order_qty" => %w[min_order_qty moq minimum_order_quantity الحد_الأدنى_للطلب],
      "category" => %w[category التصنيف الفئة],
      "stock" => %w[stock quantity available_quantity الكمية الكمية_المتوفرة المخزون]
    }.freeze

    module_function

    # Returns [{ "sku" => ..., "name_ar" => ..., ... }, ...]
    def call(io, filename)
      sheet = open_sheet(io, filename)
      header, *body = sheet
      columns = header.to_a.map { |cell| field_for(cell) }
      body.filter_map do |cells|
        row = columns.zip(cells.to_a).each_with_object({}) { |(field, value), hash| hash[field] = cell_text(value) if field }
        row if row.values.any?(&:present?)
      end
    end

    def open_sheet(io, filename)
      if File.extname(filename.to_s).downcase.in?(%w[.xlsx .xls])
        Roo::Spreadsheet.open(io, extension: File.extname(filename).delete(".").to_sym).sheet(0).each.to_a
      else
        CSV.parse(io.read.force_encoding(Encoding::UTF_8).delete_prefix("﻿"))
      end
    end

    def field_for(header)
      key = header.to_s.strip.downcase.gsub(/[\s()]+/, "_").gsub(/_+/, "_").delete_suffix("_")
      HEADERS.find { |_, aliases| aliases.include?(key) }&.first
    end

    def cell_text(value)
      value.is_a?(Float) && value == value.floor ? value.to_i.to_s : value.to_s.strip
    end
  end
end
