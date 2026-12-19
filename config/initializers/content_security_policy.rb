# Content Security Policy for every page. Scripts only from our own origin plus the nonce'd importmap;
# inline style attributes are allowed (storefront theme colors are CSS variables on <body>).
# The storefront's theme preview overrides frame-ancestors for the admin (Storefront::BaseController).
Rails.application.configure do
  config.content_security_policy do |policy|
    store_hosts = "*.#{config.x.root_domain}:*"

    policy.default_src :self
    policy.script_src  :self
    policy.style_src   :self, :unsafe_inline, "https://fonts.googleapis.com"
    policy.font_src    :self, :data, "https://fonts.gstatic.com"
    # Uploads redirect to signed object storage URLs.
    policy.img_src     :self, :data, :blob, :https
    policy.connect_src :self
    # The admin theme customizer previews the storefront in an iframe.
    policy.frame_src   :self, store_hosts
    policy.frame_ancestors :self
    policy.object_src  :none
    policy.base_uri    :self
  end

  # A fresh nonce per response (the session id is empty on a visitor's first request).
  config.content_security_policy_nonce_generator = ->(request) { SecureRandom.base64(16) }
  config.content_security_policy_nonce_directives = %w[script-src]
end
