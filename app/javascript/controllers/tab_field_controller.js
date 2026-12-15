import { Controller } from "@hotwired/stimulus"

// Keeps the label of the shown tab in a form field, e.g. the ontology
// the metadata curator edits
export default class extends Controller {
  static targets = ["field"]

  save(event) {
    this.fieldTarget.value = event.target.textContent.trim()
  }
}
