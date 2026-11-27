# Phone numbers are stored in E.164 (e.g. "+966501234567"); Saudi numbers may be typed
# locally ("0501234567") or internationally ("+966 50 123 4567", "00966…").
module PhoneNumber
  E164 = /\A\+[1-9]\d{7,14}\z/

  # Returns the E.164 form of a valid number, otherwise the stripped input so validation can reject it.
  def self.normalize(value)
    parsed = Phonelib.parse(value)
    parsed.valid? ? parsed.e164 : value.to_s.strip.presence
  end
end
