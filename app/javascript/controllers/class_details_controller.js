import { Controller } from "@hotwired/stimulus"

// Loads the details of the class picked in a class picker into the frame
export default class extends Controller {
  static targets = ["frame"]

  // After form-auto-complete:selected, detail e.g. { id: "http://...T071", ontology: "STY" }
  show(event) {
    const { id, ontology } = event.detail
    const params = new URLSearchParams({ ontology: ontology, styled: false, conceptid: id })
    this.frameTarget.src = `/ajax/class_details?${params}`
  }
}
