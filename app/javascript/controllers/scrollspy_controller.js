import { Controller } from "@hotwired/stimulus"
import { ScrollSpy } from "bootstrap"

// Highlights the nav entry of the section scrolled to. Jumping to a
// section scrolls the page behind the modal too: keep it where it was
export default class extends Controller {
  static values = { nav: String }

  connect() {
    this.pageY = window.scrollY
    this.spy = ScrollSpy.getOrCreateInstance(this.element, { target: this.navValue })
  }

  disconnect() {
    this.spy.dispose()
  }

  keepPage() {
    window.scrollTo(0, this.pageY)
  }
}
