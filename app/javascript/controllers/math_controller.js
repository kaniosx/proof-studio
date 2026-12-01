import { Controller } from "@hotwired/stimulus"
import katex from "katex"

// Renders the math spans the server-side Markdown renderer marks with data-math-style.
export default class extends Controller {
  connect() {
    this.element.querySelectorAll("[data-math-style]").forEach((element) => {
      katex.render(element.textContent, element, {
        throwOnError: false,
        displayMode: element.dataset.mathStyle === "display"
      })
    })
  }
}
