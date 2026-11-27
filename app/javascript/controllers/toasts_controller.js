import { Controller } from "@hotwired/stimulus"

// Toast container. Shows toasts dispatched from JavaScript:
//   window.dispatchEvent(new CustomEvent("toast", { detail: { message: "Copied", type: "success" } }))
// type: "success" | "error" | "info" (also accepts "notice" / "alert").
export default class extends Controller {
  static targets = [ "template" ]

  show({ detail: { message, type = "info" } }) {
    const tone = { notice: "success", alert: "error" }[type] || type
    const template = this.templateTargets.find(t => t.dataset.type === tone) || this.templateTargets.find(t => t.dataset.type === "info")
    const toast = template.content.firstElementChild.cloneNode(true)
    toast.querySelector("[data-toast-target=message]").textContent = message
    this.element.append(toast)
  }
}
