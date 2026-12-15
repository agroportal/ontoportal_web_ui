import { Controller } from "@hotwired/stimulus"

// Clicks the element when the page opens at its hash, e.g. the FAIR
// details link at /ontologies/AGROVOC#fair-details
export default class extends Controller {
  static values = { hash: String }

  connect() {
    if (window.location.hash !== this.hashValue) {
      return
    }

    // Once the element's other controllers have connected: show-modal
    // binds the click that opens the modal
    setTimeout(() => this.element.click())
  }
}
