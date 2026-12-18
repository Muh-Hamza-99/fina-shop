# Fina Shops — Step-by-Step Implementation Plan

## Context
`PLAN.md` is a design doc for **Fina Shops**: a multi-tenant, bilingual (ar/en) Rails 8 wholesale storefront + RFQ/quote engine with WhatsApp, multi-rail payments (Fina Pay/mada/Tabby…), ZATCA QR, and Fina POS sync, deployed on one VM with Kamal 2. The repo is empty (only `PLAN.md`). Goal: a series of small, individually testable steps, ordered **demo-first** — the pitch flow (storefront → RFQ → merchant quote → WhatsApp simulator accept → demo payment → ZATCA QR receipt) works end-to-end by Milestone 6, then real integrations and production hardening follow.

**Choices:** Rails 8 · PostgreSQL 17 · Minitest + fixtures + Capybara system tests · Tailwind (logical `ms-/me-/ps-/pe-` utilities for RTL) · Hotwire · Solid Queue/Cache/Cable · Kamal 2.

**Gaps filled vs PLAN.md §4.1** (doc omits them): `users` (merchant staff), `categories`, `products`, `customers`, `orders`, `order_items`, `store_subscriptions`, `catalog_imports`.

**Deliberate deviation from PLAN.md §3.12:** each shop has **one location** and a **single stock count per product** (`products.stock_qty`). Multi-location inventory (`inventory_locations` / `inventory_levels`, ONLINE vs POS_STORE) is deferred; all stock changes go through `Inventory::AdjustService` so adding locations later is contained to that service and its callers.

**Conventions for every step**
- Each step = one PR-sized change ending with green `bin/rails test` (+ `test:system` when UI) and `bin/rubocop`.
- Money: `bigint *_halalas` only; a `Money`-free `Halalas` formatting helper. Never floats.
- All tenant models `belongs_to :store`, queried via `Current.store` scopes.
- Status fields: string columns + Rails `enum ... validate: true`.
- Copy: reuse FinaShop wording from `docs/copy/fina_shop.{ar,en}.json` (extracted from fina.shop) for any user-facing string; brand is "FinaShop".
- Feedback messages are toasts (`shared/_toasts`): `redirect_to …, notice:/alert:`, `turbo_stream.toast(msg, type:)`, or JS `window.dispatchEvent(new CustomEvent("toast", { detail: { message, type } }))`. Field-level validation errors stay inline.

---

## Milestone 0 — Foundation
1. ✅ **App skeleton.** `rails new fina_shop -d postgresql --css tailwind` (Rails 8, Solid trio, Kamal, Thruster included). Add `bin/dev`, CI script `bin/ci` (rubocop, brakeman, tests). *Test:* `bin/rails test` passes; `GET /up` returns 200.
2. ✅ **i18n + RTL base.** `config.i18n.available_locales = [:ar, :en]`, default `:ar`; locale from `?locale`/cookie/`Accept-Language`; layout sets `<html lang dir>`. Locale files `config/locales/{ar,en}.yml`; `i18n-tasks` gem to catch missing keys. *Test:* controller test asserts `dir="rtl"` for ar, `ltr` for en; `i18n-tasks missing` is empty.
3. ✅ **Money helpers.** `app/lib/halalas.rb` (`format(halalas, locale)` → `1,234.50 ر.س` / `SAR 1,234.50`, `from_sar(string)`), and `Vat.amount(taxable) = ((taxable * 15) + 50) / 100`. *Test:* unit tests incl. rounding edges (1, 49, 50, 333 halalas).

## Milestone 1 — Tenancy & Merchant Auth
4. ✅ **Store model.** Migration per §4.1 `stores` plus FinaShop store-settings fields: `description_ar/en`, contact (`email`, `phone`, `whatsapp_phone` as E.164 via `phonelib`, `website`), Saudi national address (`country_code` default SA, `region`, `city`, `district`, `street`, `building_number`, `postal_code`), `show_stock_default`. Subdomain validation: lowercase, reserved words (`www admin app api` …). KSA ID formats (VAT 15 digits starting/ending 3, CR 10 digits, 700 number). `national_address_complete?` gates ZATCA. *Test:* model validations, normalization, uniqueness.
5. ✅ **Tenant resolution + host routing.** Three host kinds (dev uses `lvh.me:3000`):
   - **Apex** `fina.shop` (+ `www`) → marketing, signup.
   - **Admin** `app.fina.shop` → merchant admin at the root (no `/admin` prefix).
   - **Storefront** `{slug}.fina.shop` or a store's `custom_domain` → buyer storefront; `StoreResolver` sets `Current.store` from `request.host`, 404 for unknown store.
   `Current` (`store`, `user`, `customer`); route constraints per host kind. *Test:* integration tests for apex, admin host, subdomain, custom domain, unknown host.
6. ✅ **Merchant auth (app.fina.shop).** `bin/rails generate authentication` (Rails 8) → `users`, `sessions`; one store per user (`users.store_id` + `role` owner/staff); admin sets `Current.store = Current.user.store` (never from host). Session cookie scoped to `app.fina.shop` only, so storefront/custom domains never see merchant sessions. *Test:* admin requires login; user only ever sees their own store's data; admin routes not reachable on storefront hosts.
7. ✅ **Merchant signup + trial.** `app.fina.shop/signup` (same host as the session cookie, so no cross-host handoff); apex links to it. Store names (ar/en), slug, owner name, email, password → `Signup` form object creates `Store` (`subscription_status: trialing`, `trial_ends_at: 14.days.from_now`) + owner user in one transaction, signs in and redirects to the dashboard. *Test:* system test signup → lands on admin dashboard; duplicate slug errors.
8. ✅ **Admin shell.** Bilingual sidebar layout (Dashboard, Products, Categories, Quotes, Customers, Analytics, Theme, Settings, Billing) with empty pages + locale switcher + "View store" link to `{slug}.fina.shop`. *Test:* system test navigates every nav link in both locales.

## Milestone 2 — Catalog & Inventory
9. ✅ **Categories CRUD.** `categories` (store, parent_id, name_ar/en, description_ar/en, position, active), up to three levels (main > sub > sub-sub); deleting moves subcategories up. *Test:* CRUD + tenant scoping tests.
10. ✅ **Products CRUD.** `products` (store, category, sku unique per store, name_ar/en, description_ar/en, `base_price_halalas`, `min_order_qty`, `show_price` nil → store default, `featured`, `status` draft/needs_review/active), Active Storage `images` (≤8, PNG/JPG/WebP ≤5MB). Active requires a category and a price when shown. Deleting a category uncategorizes its products and sends active ones back to review. Admin list with search/category/status filters.
11. ✅ **Price tiers.** Optional `price_tiers` (product, min_quantity ≥ 2, unit_price_halalas), deferred unique (product, min_quantity). Need a base price; each tier cheaper than the base and the tier before. `Product#unit_price_halalas_for(qty)` picks the highest tier reached, else base. Edited inline in the product form (Stimulus nested-form), with a live price preview (quantity → tier, unit price, subtotal, VAT, total, MOQ warning) computed server-side by the step 12 calculator from unsaved form values.
12. ✅ **`Wholesale::QuotePricingCalculator`.** Lines `{product, quantity, unit_price_halalas?}` + discount + shipping → per-line unit price (override, else tier, else base), line totals and errors (`invalid_quantity`, `below_moq`, `no_price`), subtotal, discount capped at subtotal, taxable = subtotal − discount + shipping, 15% VAT, total. Buyer mode enforces MOQ and allows unpriced lines; merchant mode (`enforce_moq: false, require_prices: true`).
13. ✅ **Stock count.** `products.stock_qty` (default 0, `>= 0` check). `Inventory::AdjustService` (`delta:` or `set_to:`, `reason:`, `user:`) locks the product row, raises `Inventory::InsufficientStock` instead of going negative, and logs every change in `stock_adjustments` (delta, quantity_after, reason). Stock column on the product list. Concurrency test: 5 threads, 3 in stock → exactly 3 succeed.
14. ✅ **Bulk stock/MOQ editor.** `app.fina.shop/inventory` ("Update stock" on Products): grid of products with Stock and MOQ inputs, same search/category filters. Only changed rows are saved (hidden original values); stock via `Inventory::AdjustService` `set_to:` as `manual_count` by the current user; each row fails on its own with inline errors while the rest save.

## Milestone 3 — Storefront & Buyer Auth
15. ✅ **Storefront theme v1.** `storefront` layout (store header with main categories, contact footer). Home (hero, category chips, featured + all products), category pages (incl. subcategory products, breadcrumbs), product pages (gallery, SKU, MOQ badge, price excl. VAT, tier bands from `unit_price_halalas_for`, stock if the store shows it). Only active products in visible categories; hidden prices render "Price on request" and never appear in the HTML.
16. ✅ **Quick-order grid + quote cart.** `QuoteCart` (session, per store, `{product_id => qty}`, drops invisible products, priced by the step 12 calculator). "Add to Quote" on product pages (Turbo Stream toast + header count), `/quick-order` grid (search, category, many quantities at once), `/cart` with live re-pricing (auto-submit + Turbo Stream), MOQ warnings, remove. Hidden-price lines show "Price on request" and suppress cart totals. Toasts moved to the bottom corner app-wide so they never cover header actions.
17. ✅ **Customers + phone normalization.** `customers` (store, `phone` E.164 unique per store, name, company_name, vat_number, `address` jsonb with region/city/district/street/building_number/postal_code). Shared `PhoneNumber.normalize` (phonelib, default SA) used by Store and Customer; `normalizes` also applies to lookups, so any local/international format finds the same customer. Admin Customers list with search.
18. ✅ **`Auth::PhoneOtpService` + OTP delivery stub.** `phone_otps` (store, phone, HMAC `code_digest`, expires_at, attempts, verified_at). 6-digit codes, 5-min lifetime, 5 attempts, newest code only; per phone ≤1 per 30s and ≤5/hour, plus per-IP `rate_limit`. Delivery via `config.x.otp_deliverer` (`Otp::LogDeliverer` in dev, which also shows the code in a toast; `Otp::TestDeliverer` in tests). Signed host-only `customer_id` cookie (30 days) → `Current.customer`, always scoped to `Current.store`. Storefront sign-in (phone → code), account page (name, company, VAT, city), `return_to` (relative paths only), cart prompts signed-out buyers to sign in.

## Milestone 4 — Quotes (core demo)
19. ✅ **Quote schema.** `quote_requests` (store, customer, per-store `reference_code` `Q-<year>-<seq>` from an atomic `stores.quote_sequence` counter, `public_token` (has_secure_token, 32 chars), status enum, notes, rejection_reason, halala totals, quoted_at/expires_at/responded_at), `quote_items` (product nullified on delete; sku/name_ar/name_en snapshots, requested qty/price (price nil when hidden), quoted qty/price, line total), `quote_events` (actor_type buyer/merchant/system/whatsapp, optional user, action, note, metadata; read-only once saved).
20. ✅ **Buyer submits RFQ.** `Quotes::SubmitService` reprices the cart, refuses empty carts and below-MOQ lines, then in one transaction creates the request (with the buyer's estimate only when every price was visible), item snapshots (requested price nil for hidden prices) and a `submitted` buyer event, and clears the cart. Cart shows notes + "Send request" to signed-in buyers; confirmation page with reference code; "My requests" list (buyers only see their own). Shared `quote_requests.statuses.*` labels + `quote_status_badge`.
21. ✅ **`Quotes::TransitionService`.** Events view/quote/request_revision/accept/reject/expire/convert with allowed `from` statuses and actors (merchant views and quotes; buyer/WhatsApp accept, reject, request revision; system expires and converts). Row lock + transaction, timestamps (quoted_at, responded_at), rejection_reason, `QuoteEvent` per change; `Quotes::InvalidTransition` otherwise; accepting an expired quote is refused.
22. ✅ **Merchant quote inbox + reply.** Admin Quote Requests list (All / Needs reply / Awaiting buyer / Closed with counts, search by reference, name, phone, company). Opening a `submitted` request marks it `viewed`. Request page: editable lines (quoted qty + unit price in SAR, defaulting to the requested/tier price), shipping, discount, validity date (default +7 days), message, "Preview totals" and "Send Quote" via `Quotes::SendQuoteService` (merchant-mode calculator, then `quote` transition); read-only quote once sent; customer info with WhatsApp link, buyer notes, timeline of events. Customers list gains request count and last request.
23. ✅ **Buyer quote page `/quotes/:token`.** Secret-link quotation page (no sign-in, store-scoped token): quoted lines, subtotal/discount/shipping/VAT/total, merchant message, validity. While quoted and unexpired: Accept (with confirm), Request changes (note → `revised`), Reject (reason). Other states show an explanation. Signed-in buyers get "View quotation" on their request page.
24. ✅ **Orders on accept.** `orders` (store, customer, quote_request unique, per-store `number` `O-<year>-<seq>` from `stores.order_sequence`, status pending_payment/paid/fulfilled/canceled, halala totals, paid_at) + `order_items` (snapshots, quantity, unit price, line total). The accept transition creates the order in the same transaction (`Order.from_quote!`). Buyer quote page shows the order and pending payment; admin request page shows the order number.
25. ✅ **Live updates.** Turbo 8 page refreshes (`turbo_refreshes_with morph`): `Quotes::Broadcaster` sends a refresh to `[store, :quote_requests]` (admin inbox + request pages) and to the quote request (buyer quotation + request pages) after every submit/transition, so each viewer re-renders in their own locale. Quote form is `data-turbo-permanent` so refreshes never wipe typing. Cable connections open to storefront visitors too (stream names are signed). Test cable adapter is async; system test with merchant + buyer sessions.
26. ✅ **Expiry sweep.** `Quotes::ExpireJob` expires `quoted` requests past `expires_at` through the transition service (system actor, logged, broadcast); scheduled every 15 minutes in `config/recurring.yml` (production).

## Milestone 5 — WhatsApp (simulator first)
27. ✅ **`whatsapp_messages` + channel abstraction.** `whatsapp_messages` (store, quote_request, unique `wa_message_id`, direction, phone, delivery_status, message_kind, body, raw_payload). `Whatsapp.channel` from `config.x.whatsapp_channel` (`Whatsapp::DemoChannel` for now). Sending a quote enqueues `Whatsapp::NotifyQuoteJob`, which stores and delivers a Cloud API interactive message (bilingual body + link, buttons `accept:/reject:/revise:<token>`).
28. ✅ **Demo WhatsApp simulator panel.** `Whatsapp::InboundProcessor` handles Cloud API webhook payloads per store: dedupes by `wa_message_id`, records inbound messages, turns `accept/reject/revise:<token>` button replies into transitions (actor `whatsapp`) only when the sender is the quote's customer, and sends a bilingual confirmation. Admin `app.fina.shop/demo/whatsapp` (sidebar "WhatsApp simulator"): phone-style threads; buttons and typed replies build real-format webhook payloads (`Whatsapp::SimulatedWebhook`) and go through the processor; live via Turbo refresh.

## Milestone 6 — Payments (demo) & ZATCA → **end-to-end demo complete**
29. ✅ **`payment_transactions` + `Payments::GatewayRouter`.** Schema per §4.1 (unique provider+external_id and idempotency_key). Router maps fina_pay→Fina Pay, mada/apple_pay/stc_pay→Moyasar, tabby→Tabby and uses the real adapter only when `credentials.payments.<provider>` exists; otherwise `Payments::DemoAdapter` (approve/decline).
30. ✅ **`Payments::SettleOrderService`.** Locks transaction + order; idempotent (paid/failed transactions return as-is); a paid verdict must match the order total and SAR exactly or the transaction fails (`amount_mismatch`); then transaction and order become paid, stock is taken out (`order_paid`; if stock ran short meanwhile it goes to 0 and `orders.metadata.stock_short` is set) and the quote moves to `converted_to_order`. Declines mark the transaction failed and leave the order payable. Broadcasts now wait for `after_all_transactions_commit`.
31. ✅ **Buyer checkout page.** Accepted quotation → "Pay now" → `/quotes/:token/checkout` (Fina Pay preselected; mada, Apple Pay, STC Pay, Tabby) → `PaymentTransaction` via the router → provider checkout. Demo provider page `/pay/demo/:external_id` (Approve / Decline) verifies and settles; declines return to checkout for a retry with a new transaction. Admin request page shows the order's payment status. Offline rails come in step 52.
32. ✅ **`Zatca::QrEncoder` + receipt.** Phase 1 TLV (seller name, VAT number, ISO-8601 time, total, VAT) Base64, matching ZATCA's published sample; `decode` for tests. `/quotes/:token/receipt`: printable bilingual simplified tax invoice with the QR as SVG (`rqrcode`), linked from the paid quotation and the admin request page. Settling a payment sends a WhatsApp confirmation with the invoice link (`Whatsapp::NotifyPaymentJob`). PDF export is left to the browser's print-to-PDF for now.
33. ✅ **Demo seed + landing page.** `db/seeds/demo.rb` (idempotent, through the real services): `elshohail` store with full KSA identity, owner `demo@fina.shop` / `demo-password`, 3-level categories, 8 products with tiers/stock (one hidden price, one needs-review import), 4 buyers, quotes in all 8 states incl. WhatsApp threads, a pending order and a paid order with a ZATCA invoice. Landing page "Open demo store" signs into the demo admin via a 10-minute signed link (`Demo`, `DEMO_MODE`), plus a storefront link. System test runs the whole pitch end to end.

## Milestone 7 — Dashboard & Analytics
34. ✅ **Dashboard KPIs + priority panel.** `Dashboard::Kpis` (products active vs draft/review, open requests needing reply vs awaiting buyer, accepted value, pending payments) cached under a key built from counts + latest updated_at of quotes, orders and products. Priority panel (unquoted, revision requests, quotes expiring within 48h), setup strip (Fina Pay live/demo, ZATCA readiness, POS sync, trial days left), live activity feed of quote events.
35. ✅ **Visit tracking.** `page_visits` (store, product, path, visitor_hash, visited_on) written by `Analytics::RecordVisitJob` from storefront home/category/product GETs (`VisitTracking`); bots skipped by user agent; visitors identified only by a daily-rotating salted HMAC of IP + UA. Dashboard adds Monthly Views (+ today) and Conversion Rate (requests / unique visitors, 30 days).
36. **Analytics page.** Funnel, quote→accept, quote→paid, avg quote value, median response time, by day/category. *Test:* query object unit tests with known fixtures.

## Milestone 8 — Onboarding & AI Import
37. **Onboarding wizard (3 steps).** KSA identity (700 number, CR, 15-digit VAT validation starting/ending with 3), import step, payments/channel defaults. Dashboard banner until complete. *Test:* VAT validator tests; system test wizard.
38. **CSV/Excel import (no AI).** `catalog_imports` + rows; `roo` parse → rows validated → Needs Review drawer → publish. *Test:* fixture CSV with missing price lands in Needs Review.
39. **`Catalog::AiImportJob`.** Claude API (`anthropic` gem, model `claude-sonnet-5-5`, structured JSON output) for URL/text/CSV normalization into same row format; confidence flags → Needs Review. Behind an adapter so tests use a stub. *Test:* job test with stubbed client response.
40. **AI copy & tier suggestions.** Button on product form → bilingual description + tier suggestion (Turbo Frame). *Test:* stubbed service test.

## Milestone 9 — Themes & Shops UX
41. **Theme config + customizer.** `theme_config` jsonb schema (template, colors, logo, hero banner ar/en, featured products); live preview iframe. *Test:* config validation; system test change color → preview updates.
42. **2 more templates.** Partials switched by `theme_config.template`. *Test:* render test per template.
43. **Reorder.** Clone accepted quote / paid order into new cart at current tier pricing. *Test:* service test.
44. **Custom domains.** Admin field + DNS instructions; resolver already supports it. *Test:* integration test.
45. **Postgres RLS.** Policies on tenant tables using `SET app.current_store_id` per request (around_action), app user non-superuser. *Test:* raw SQL cross-tenant read returns nothing.

## Milestone 10 — Real Integrations
46. **WhatsApp Cloud API.** `Whatsapp::CloudApiClient` (send text/template/interactive), webhook `GET` verify + `POST` `X-Hub-Signature-256` HMAC, `webhook_events` dedupe, `WebhookProcessorJob`, `wa_message_id` dedupe, 24h window → template vs free-form. *Test:* signature tests, webhook fixture payloads, WebMock for Graph API.
47. **Real OTP delivery.** WhatsApp auth template + SMS fallback (Unifonic/Twilio adapter). *Test:* WebMock.
48. **Email.** Action Mailer quote summary (PDF attached), order receipt. *Test:* mailer tests.
49. **mada / Apple Pay / STC Pay via Moyasar adapter.** Checkout + 3DS redirect + server-side verify (`paid`, exact amount, SAR) + webhook. Apple Pay domain association file route. *Test:* WebMock + webhook fixtures.
50. **Tabby adapter.** Checkout session, webhook authorization, capture on fulfillment, refund/cancel. *Test:* WebMock.
51. **Fina Pay adapter.** Against Fina's API (or contract-stub until spec available). *Test:* WebMock.
52. **Offline rails.** Bank transfer (IBAN + receipt upload, merchant confirms), COD, net terms for approved customers. *Test:* system tests.
53. **Fina POS sync.** `PosSync::EventPublisher` (`inventory.adjusted`, `order.paid`) via Solid Queue with exponential backoff + dead-letter table and admin retry; inbound stock webhook sets the product's single `stock_qty` (SKU mapped via `external_pos_sku`); **POS Sync Simulator** demo panel. *(If POS branches need separate stock, introduce multi-location inventory here.)* *Test:* retry/backoff job tests; simulator system test.

## Milestone 11 — Subscriptions
54. **`store_subscriptions` + `Billing::ProviderAdapter`.** Stripe Billing adapter + idempotent webhooks; trial→active/past_due/canceled; billing page. *Test:* webhook state-machine tests.
55. **Plan gating.** `Plan` limits (SKU count, custom domain, staff users, POS sync) enforced via policy object; trial-expiry banner. *Test:* limit enforcement tests.

## Milestone 12 — Production & Deploy
56. **Storage + config.** Active Storage S3-compatible service (R2/MinIO), credentials per env. *Test:* boot in production mode locally with MinIO in docker.
57. **Kamal 2 deploy.** `config/deploy.yml` with `web` + dedicated `job` role (`SOLID_QUEUE_IN_PUMA` off), Postgres 17 accessory, wildcard TLS for `*.fina.shop` (DNS challenge). *Test:* `kamal deploy` to staging VM; `/up` healthy; demo script runs.
58. **Backups + monitoring.** Daily `pg_dump` → R2 via recurring job/cron accessory; restore drill doc; error tracking. *Test:* restore a backup to a scratch DB.
59. **Hardening pass.** Brakeman clean, rate limits on OTP/webhooks, CSP, audit of tenant scoping, load test (k6) catalog + quote endpoints on 4 GB VM.

---

## Verification (overall)
- Every step: `bin/ci` green (rubocop, brakeman, `bin/rails test`, `bin/rails test:system`).
- After step 33: run `bin/rails db:seed` then `bin/dev`, open `http://lvh.me:3000` → "Open demo store" and walk the pitch script manually in both ar and en (RTL layout check), with the WhatsApp simulator and payment simulator in a second window to confirm live Turbo updates.
- After step 57: repeat the pitch script against the staging VM.
