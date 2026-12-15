import { Controller } from "@hotwired/stimulus"

const DAY_MS = 24 * 60 * 60 * 1000

// A notice the visitor can close. The server skips it while the cookie
// is set, e.g. "maintenance_notice=true" for a year
export default class extends Controller {
  static values = { cookie: String, days: Number }

  close() {
    const expires = new Date(Date.now() + this.daysValue * DAY_MS)
    document.cookie = `${this.cookieValue}=true; expires=${expires.toUTCString()}`
    this.element.remove()
  }
}
