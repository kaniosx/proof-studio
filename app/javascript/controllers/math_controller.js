import { Controller } from "@hotwired/stimulus"
import katex from "katex"

// Renders the math spans the server-side Markdown renderer marks with data-math-style.
export default class extends Controller {
  connect() {
    this.element.querySelectorAll("[data-math-style]").forEach((element) => {
      // Turbo's cache restores already-rendered KaTeX; keep the TeX source outside the rendered output.
      element.dataset.mathSource ??= element.textContent
      katex.render(element.dataset.mathSource, element, {
        throwOnError: false,
        displayMode: element.dataset.mathStyle === "display"
      })
    })
  }
}
