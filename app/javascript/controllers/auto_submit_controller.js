import { Controller } from "@hotwired/stimulus"

// Submits the form shortly after its inputs change (e.g. cart quantities).
export default class extends Controller {
  submit() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.element.requestSubmit(), 400)
  }
}
