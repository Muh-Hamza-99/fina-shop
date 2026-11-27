module ToastsHelper
  TOAST_TONES = { "notice" => :success, "success" => :success, "alert" => :error, "error" => :error }.freeze

  # Maps flash keys (notice/alert, or success/error/info) to a toast tone.
  def toast_tone(type)
    TOAST_TONES.fetch(type.to_s, :info)
  end
end
