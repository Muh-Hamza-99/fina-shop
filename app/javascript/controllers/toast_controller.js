import { Controller } from "@hotwired/stimulus"

// A single toast: slides in, dismisses itself after a delay (paused while hovered or focused).
export default class extends Controller {
  static targets = [ "message" ]
  static values = { duration: { type: Number, default: 5000 } }

  connect() {
    requestAnimationFrame(() => this.element.classList.remove("opacity-0", "-translate-y-2"))
    this.resume()
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  pause() {
    clearTimeout(this.timer)
  }

  resume() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.dismiss(), this.durationValue)
  }

  dismiss() {
    clearTimeout(this.timer)
    this.element.classList.add("opacity-0", "-translate-y-2")
    setTimeout(() => this.element.remove(), 200)
  }
}
