import { Controller } from "@hotwired/stimulus"

// The permanent link modal of a class: shows the PURL carried by the link
// button that opened it (data-current-purl)
export default class extends Controller {
  static targets = ["field"]

  fill(event) {
    this.fieldTarget.value = event.relatedTarget.dataset.currentPurl
  }

  select() {
    this.fieldTarget.select()
  }
}
