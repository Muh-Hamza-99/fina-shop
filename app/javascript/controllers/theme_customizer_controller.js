import { Controller } from "@hotwired/stimulus"

// Admin theme form: sends unsaved colors and hero text to the storefront preview iframe as you type.
export default class extends Controller {
  static targets = [ "frame" ]
  static values = { origin: String }

  update() {
    const value = name => this.element.elements.namedItem(`store[theme][${name}]`)?.value || ""
    this.frameTarget.contentWindow?.postMessage({
      type: "fina:theme-preview",
      accent: value("accent_color"),
      brand: value("brand_color"),
      hero: {
        title: { ar: value("hero_title_ar"), en: value("hero_title_en") },
        subtitle: { ar: value("hero_subtitle_ar"), en: value("hero_subtitle_en") }
      }
    }, this.originValue)
  }
}
