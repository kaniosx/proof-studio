import { Controller } from "@hotwired/stimulus"

// Live preview: posts the statement to the server renderer (debounced) and swaps in the
// returned fragment. The fragment carries data-controller="math", so Stimulus connects a
// fresh math controller on insertion and KaTeX renders it — no duplicated KaTeX logic here.
export default class extends Controller {
  static targets = [ "input", "output" ]
  static values = { url: String, delay: { type: Number, default: 300 } }

  disconnect() {
    clearTimeout(this.timeout)
    this.abortController?.abort()
  }

  update() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.render(), this.delayValue)
  }

  async render() {
    this.abortController?.abort()
    this.abortController = new AbortController()

    try {
      const response = await fetch(this.urlValue, {
        method: "POST",
        headers: { "X-CSRF-Token": this.csrfToken, "Accept": "text/html" },
        body: new URLSearchParams({ statement: this.inputTarget.value }),
        signal: this.abortController.signal
      })
      if (response.ok) {
        this.outputTarget.innerHTML = await response.text()
      } else if (response.status === 422) {
        // An expired CSRF token: the meta tag will not change until the page reloads.
        this.showUnavailable("HTTP 422", "Reload the page to retry.")
      } else {
        this.showUnavailable(`HTTP ${response.status}`)
      }
    } catch (error) {
      if (error.name === "AbortError") return
      this.showUnavailable("network error")
    }
  }

  // Replaces the stale preview so it never looks current after a failed request.
  showUnavailable(reason, hint = "Keep typing to retry.") {
    const message = document.createElement("p")
    message.className = "text-sm text-gray-500"
    message.textContent = `Preview unavailable (${reason}). ${hint}`
    this.outputTarget.replaceChildren(message)
  }

  get csrfToken() {
    return document.querySelector("meta[name='csrf-token']")?.content
  }
}
