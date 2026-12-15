import { Controller } from "@hotwired/stimulus"

const WIDGET_URL = "/widgets/jquery.ncbo.tree-2.0.2.js"

// Demo of the public tree widget. It is a jQuery plugin: draw it the way
// a site embedding it does, $(element).NCBOTree({...})
export default class extends Controller {
  static values = { apikey: String, ontology: String, uiUrl: String, apiUrl: String }

  connect() {
    this.#loadWidget().then(() => this.#draw())
  }

  #loadWidget() {
    if (window.jQuery.fn.NCBOTree) {
      return Promise.resolve()
    }

    return new Promise((resolve) => {
      const script = document.createElement("script")
      script.src = WIDGET_URL
      script.onload = resolve
      document.head.append(script)
    })
  }

  #draw() {
    window.jQuery(this.element).NCBOTree({
      apikey: this.apikeyValue,
      ontology: this.ontologyValue,
      ncboUIURL: this.uiUrlValue,
      ncboAPIURL: this.apiUrlValue
    })
  }
}
