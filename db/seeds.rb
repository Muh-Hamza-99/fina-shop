# Demo data for pitches and local development: the "elshohail" wholesale store with products,
# buyers and quotes in every state. Idempotent: running it again changes nothing.
#
#   bin/rails db:seed
#   → admin:      http://app.lvh.me:3000 (demo@fina.shop / demo-password), or "Open demo store" on the landing page
#   → storefront: http://elshohail.lvh.me:3000
require_relative "seeds/demo"

Seeds::Demo.run
