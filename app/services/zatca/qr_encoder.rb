module Zatca
  # ZATCA Phase 1 QR payload: TLV (tag byte, length byte, UTF-8 value) for seller name, VAT number,
  # invoice timestamp (ISO 8601), total with VAT and VAT amount, Base64-encoded.
  module QrEncoder
    module_function

    def call(seller_name:, vat_number:, timestamp:, total_halalas:, vat_halalas:)
      fields = [ seller_name, vat_number, timestamp.utc.iso8601, amount(total_halalas), amount(vat_halalas) ]
      tlv = fields.each_with_index.map do |value, index|
        bytes = value.to_s.encode(Encoding::UTF_8).b
        raise ArgumentError, "ZATCA field #{index + 1} is longer than 255 bytes" if bytes.bytesize > 255

        [ index + 1, bytes.bytesize ].pack("CC") + bytes
      end
      Base64.strict_encode64(tlv.join)
    end

    def for_order(order)
      store = order.store
      call(seller_name: store.name(:ar), vat_number: store.vat_number, timestamp: order.paid_at,
        total_halalas: order.total_halalas, vat_halalas: order.vat_halalas)
    end

    def decode(base64)
      bytes = Base64.strict_decode64(base64).b
      fields = {}
      until bytes.empty?
        tag, length = bytes.unpack("CC")
        fields[tag] = bytes.byteslice(2, length).force_encoding(Encoding::UTF_8)
        bytes = bytes.byteslice(2 + length..)
      end
      fields
    end

    def amount(halalas) = format("%.2f", halalas / 100r)
  end
end
