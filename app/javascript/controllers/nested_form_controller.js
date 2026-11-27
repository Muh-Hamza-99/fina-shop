import { Controller } from "@hotwired/stimulus"

// Adds and removes rows for accepts_nested_attributes_for fields.
// New rows come from a <template> whose child index is NEW_RECORD.
export default class extends Controller {
  static targets = [ "template", "container" ]

  add() {
    const html = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, Date.now().toString())
    this.containerTarget.insertAdjacentHTML("beforeend", html)
  }

  remove(event) {
    const row = event.target.closest("[data-nested-form-row]")
    const destroy = row.querySelector("input[name$='[_destroy]']")

    if (row.dataset.newRecord === "true") {
      row.remove()
    } else {
      destroy.value = "1"
      row.hidden = true
    }
    this.dispatch("removed")
  }
}
