import { Controller } from "@hotwired/stimulus"

// Storefront side of the theme customizer's live preview: applies unsaved colors and hero text
// posted by the admin page that frames it (and only from that origin).
export default class extends Controller {
  static targets = [ "heroTitle", "heroSubtitle" ]
  static values = { origin: String }

  connect() {
    this.receive = this.receive.bind(this)
    window.addEventListener("message", this.receive)
  }

  disconnect() {
    window.removeEventListener("message", this.receive)
  }

  receive(event) {
    if (event.origin !== this.originValue || event.data?.type !== "fina:theme-preview") return
    const { accent, brand, hero } = event.data

    // Same tokens as StoreTheme#css_variables.
    const style = document.body.style
    style.setProperty("--color-lime", accent)
    style.setProperty("--color-lime-strong", `color-mix(in oklab, ${accent} 88%, black)`)
    style.setProperty("--color-lime-soft", `color-mix(in oklab, ${accent} 30%, white)`)
    style.setProperty("--color-lime-line", `color-mix(in oklab, ${accent} 55%, white)`)
    style.setProperty("--color-indigo", brand)

    const english = document.documentElement.lang === "en"
    const pick = ({ ar, en }) => (english ? en || ar : ar || en)
    this.setText(this.hasHeroTitleTarget && this.heroTitleTarget, pick(hero.title))
    this.setText(this.hasHeroSubtitleTarget && this.heroSubtitleTarget, pick(hero.subtitle))
  }

  setText(element, text) {
    if (!element) return
    element.textContent = text || element.dataset.fallback
    element.hidden = !element.textContent.trim()
  }
}
