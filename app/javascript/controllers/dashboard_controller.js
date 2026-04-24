import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content"]
  static values = {
    refreshEvery: Number,
    refreshUrl: String
  }

  connect() {
    this.startPolling()
  }

  disconnect() {
    clearInterval(this.timer)
  }

  startPolling() {
    if (!this.hasRefreshUrlValue) return

    this.timer = setInterval(() => {
      this.refresh()
    }, this.refreshEveryValue * 1000)
  }

  async refresh() {
    const response = await fetch(this.refreshUrlValue, {
      headers: {
        Accept: "application/json"
      }
    })

    if (!response.ok) return

    const payload = await response.json()
    if (this.hasContentTarget) {
      this.contentTarget.outerHTML = payload.html
    }
  }
}
