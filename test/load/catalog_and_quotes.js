// k6 load test for the busiest buyer paths: storefront home, a product page and adding to the quote
// cart. Run against staging (never production data):
//   k6 run -e BASE_URL=https://elshohail.staging.fina.shop -e PRODUCT_PATH=/products/mx-20 -e PRODUCT_ID=1 test/load/catalog_and_quotes.js
// Target on a 4 GB VM: p95 < 400ms and < 1% errors at 50 concurrent buyers.
import http from "k6/http"
import { check, sleep } from "k6"

export const options = {
  stages: [
    { duration: "1m", target: 20 },
    { duration: "3m", target: 50 },
    { duration: "1m", target: 0 }
  ],
  thresholds: {
    http_req_failed: [ "rate<0.01" ],
    http_req_duration: [ "p(95)<400" ]
  }
}

const BASE = __ENV.BASE_URL
const PRODUCT = __ENV.PRODUCT_PATH
const PRODUCT_ID = __ENV.PRODUCT_ID

export default function () {
  const home = http.get(`${BASE}/`)
  check(home, { "home 200": (r) => r.status === 200 })

  const product = http.get(`${BASE}${PRODUCT}`)
  check(product, { "product 200": (r) => r.status === 200 })

  // Add to the quote cart with the page's CSRF token (session cookie is kept per virtual user).
  const token = product.html().find("meta[name=csrf-token]").attr("content")
  const add = http.post(`${BASE}/cart/items`, { product_id: PRODUCT_ID, quantity: "5", authenticity_token: token }, { redirects: 0 })
  check(add, { "added to cart": (r) => [ 200, 302, 303 ].includes(r.status) })

  sleep(1)
}
