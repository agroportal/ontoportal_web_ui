import { Controller } from '@hotwired/stimulus'

// Remembered across ontologies and visits until turned off
const STORAGE_KEY = 'tree-paths-mode'
const TREE_MODE_PARAM = 'tree_mode'
const CONCEPT_PARAM = 'conceptid'
// tree_mode values, as in ClassTreeService::PathMode
const PathMode = Object.freeze({ SINGLE: 'single', ALL: 'paths' })

// Connects to data-controller="tree-paths-toggle"
//
// Switches the class tree between the single path to the selected class and
// every parent path to it, by setting tree_mode=paths on the tree frame's src,
// which reloads the frame.
export default class extends Controller {
  static values = { frameId: { type: String, default: 'concepts_tree_view' } }
  static classes = ['active']

  connect () {
    // A stored preference applies to pages opened without tree_mode
    if (this.#storedMode() === PathMode.ALL && this.#frameMode() !== PathMode.ALL) {
      this.#setMode(PathMode.ALL)
    }
  }

  toggle () {
    this.#setMode(this.#frameMode() === PathMode.ALL ? PathMode.SINGLE : PathMode.ALL)
  }

  // Keeps paths mode on the class selected in the tree. Clicking a node only
  // updates the details pane, so the tree would keep showing the previous
  // class's paths, or the root list when the tab opened on none.
  follow (event) {
    if (this.#frameMode() !== PathMode.ALL) {
      return
    }

    const frame = document.getElementById(this.frameIdValue)
    if (!frame?.contains(event.target)) {
      return
    }

    if (event.detail?.data?.conceptid === this.#frameConceptId()) {
      return
    }

    this.#setMode(PathMode.ALL)
  }

  #setMode (mode) {
    const frame = document.getElementById(this.frameIdValue)
    const src = frame?.getAttribute('src')
    if (!src) {
      return
    }

    const url = new URL(src, document.location.origin)
    if (mode === PathMode.ALL) {
      url.searchParams.set(TREE_MODE_PARAM, mode)
    } else {
      url.searchParams.delete(TREE_MODE_PARAM)
    }

    // Rebuild around the class selected in the tree: clicking a node only
    // updates the details pane, leaving the frame's conceptid stale
    const conceptId = this.#selectedConceptId()
    if (conceptId) {
      url.searchParams.set(CONCEPT_PARAM, conceptId)
    }

    this.#storeMode(mode)
    this.#reflect(mode)
    frame.setAttribute('src', url.pathname + url.search)
  }

  #selectedConceptId () {
    const active = document.querySelector('#sd_content a.tree-link.active')
    return active ? (active.dataset.conceptid || active.id || null) : null
  }

  #frameMode () {
    const src = document.getElementById(this.frameIdValue)?.getAttribute('src')
    if (!src) {
      return PathMode.SINGLE
    }

    const mode = new URL(src, document.location.origin).searchParams.get(TREE_MODE_PARAM)
    return mode === PathMode.ALL ? PathMode.ALL : PathMode.SINGLE
  }

  // Class the tree was built around, e.g. "root" when the tab opened on none
  #frameConceptId () {
    const src = document.getElementById(this.frameIdValue)?.getAttribute('src')
    if (!src) {
      return null
    }

    return new URL(src, document.location.origin).searchParams.get(CONCEPT_PARAM)
  }

  #reflect (mode) {
    const on = mode === PathMode.ALL
    if (this.hasActiveClass) {
      this.element.classList.toggle(this.activeClass, on)
    }
    this.element.setAttribute('aria-pressed', on.toString())
  }

  // localStorage throws when disabled (private mode): the mode then works for
  // this page only
  #storedMode () {
    try {
      return window.localStorage.getItem(STORAGE_KEY)
    } catch {
      return null
    }
  }

  #storeMode (mode) {
    try {
      if (mode === PathMode.ALL) {
        window.localStorage.setItem(STORAGE_KEY, mode)
      } else {
        window.localStorage.removeItem(STORAGE_KEY)
      }
    } catch {
      // not remembered, see #storedMode
    }
  }
}
