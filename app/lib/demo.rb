# The public demo store ("Open demo store" on the landing page). Turned off with DEMO_MODE=false.
module Demo
  TOKEN_LIFETIME = 10.minutes

  module_function

  def enabled? = Rails.configuration.x.demo_mode

  def store = Store.find_by(subdomain: Rails.configuration.x.demo_store_subdomain)

  def owner = store&.users&.owner&.order(:id)&.first

  # Short-lived signed link that signs the visitor into the demo admin; nil when the demo is off or not seeded.
  def sign_in_token
    return unless enabled? && (user = owner)

    verifier.generate(user.id, purpose: :demo_sign_in, expires_in: TOKEN_LIFETIME)
  end

  def user_for(token)
    return unless enabled?

    id = verifier.verified(token.to_s, purpose: :demo_sign_in)
    owner if id && owner&.id == id
  end

  def verifier = Rails.application.message_verifier(:demo_sign_in)
end
