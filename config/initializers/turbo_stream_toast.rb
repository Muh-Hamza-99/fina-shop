# turbo_stream.toast("Saved", type: :notice) appends a toast (see app/views/shared/_toasts.html.erb).
module TurboStreamToast
  def toast(message, type: :notice)
    append "toasts", partial: "shared/toast", locals: { message: message, type: type }
  end
end

Rails.application.config.to_prepare do
  Turbo::Streams::TagBuilder.include(TurboStreamToast)
end
