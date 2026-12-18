import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Product form AI assistant: sends the product basics, renders the suggestion, and copies
// accepted descriptions or tiers into the form (tiers go through the nested-form rows).
export default class extends Controller {
  static targets = [ "button" ]
  static values = { url: String, error: String }

  static FIELDS = /^(authenticity_token|product\[(name_ar|name_en|sku|category_id|base_price|min_order_qty|description_ar|description_en)\])$/

  async generate() {
    const data = new FormData()
    for (const [ name, value ] of new FormData(this.element)) {
      if (this.constructor.FIELDS.test(name)) data.append(name, value)
    }

    const button = this.buttonTarget
    const label = button.textContent
    button.disabled = true
    button.textContent = button.dataset.loadingText

    try {
      const response = await fetch(this.urlValue, {
        method: "POST",
        body: data,
        headers: { Accept: "text/vnd.turbo-stream.html", "X-CSRF-Token": document.querySelector("meta[name=csrf-token]")?.content }
      })
      if (!response.ok) throw new Error(`AI suggestion failed (${response.status})`)
      Turbo.renderStreamMessage(await response.text())
    } catch (error) {
      console.error(error)
      window.dispatchEvent(new CustomEvent("toast", { detail: { message: this.errorValue, type: "error" } }))
    } finally {
      button.disabled = false
      button.textContent = label
    }
  }

  applyDescriptions({ params: { ar, en } }) {
    this.setValue("product[description_ar]", ar)
    this.setValue("product[description_en]", en)
  }

  applyTiers({ params: { tiers } }) {
    const nestedElement = this.element.querySelector("[data-controller~='nested-form']")
    const nestedForm = this.application.getControllerForElementAndIdentifier(nestedElement, "nested-form")

    nestedForm.containerTarget.querySelectorAll("[data-nested-form-row]").forEach(row => {
      if (row.dataset.newRecord === "true") return row.remove()
      row.querySelector("input[name$='[_destroy]']").value = "1"
      row.hidden = true
    })

    tiers.forEach(tier => {
      nestedForm.add()
      const row = nestedForm.containerTarget.lastElementChild
      row.querySelector("input[name$='[min_quantity]']").value = tier.min_quantity
      row.querySelector("input[name$='[unit_price]']").value = tier.unit_price
    })
    // Refresh the price preview.
    nestedElement.dispatchEvent(new Event("input", { bubbles: true }))
  }

  setValue(name, value) {
    const field = this.element.elements.namedItem(name)
    field.value = value
    field.dispatchEvent(new Event("input", { bubbles: true }))
  }
}
