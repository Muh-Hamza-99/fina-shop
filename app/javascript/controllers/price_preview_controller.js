import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Product form price preview: posts the form's pricing fields and a quantity, renders the Turbo Stream reply.
export default class extends Controller {
  static values = { url: String, error: String }

  // Only these fields affect pricing; everything else in the form (and the photos) stays out of the request.
  static FIELDS = /^(preview_quantity|authenticity_token|product\[(base_price|min_order_qty|price_tiers_attributes)\])/

  refresh() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.load(), 300)
  }

  async load() {
    const data = new FormData()
    for (const [ name, value ] of new FormData(this.element.closest("form"))) {
      if (this.constructor.FIELDS.test(name)) data.append(name, value)
    }

    try {
      const response = await fetch(this.urlValue, {
        method: "POST",
        body: data,
        headers: { Accept: "text/vnd.turbo-stream.html", "X-CSRF-Token": document.querySelector("meta[name=csrf-token]")?.content }
      })
      if (!response.ok) throw new Error(`Price preview failed (${response.status})`)
      Turbo.renderStreamMessage(await response.text())
    } catch (error) {
      console.error(error)
      window.dispatchEvent(new CustomEvent("toast", { detail: { message: this.errorValue, type: "error" } }))
    }
  }
}
