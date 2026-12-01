import { Controller } from '@hotwired/stimulus'

// Remembered per ontology: "All roots" on one doesn't change another
const STORAGE_PREFIX = 'tree-roots-mode:'
const TREE_ROOTS_PARAM = 'tree_roots'
// conceptid asking the tree for its top level
const TREE_ROOT_ID = 'root'
// tree_roots values, as in ClassTreeService::RootSet
const RootSet = Object.freeze({ PREFERRED: 'preferred', ALL: 'full' })

// Connects to data-controller="tree-roots-toggle"
//
// Radios choosing where the class tree starts: the ontology's IAO:0000700
// roots (default) or all roots up to owl:Thing. Sets tree_roots=full on the
// tree frame's src, which reloads the frame. Composes with tree-paths-toggle.
export default class extends Controller {
  static values = {
    frameId: { type: String, default: 'concepts_tree_view' },
    ontology: String
  }

  static targets = ['preferred', 'all']

  connect () {
    // A stored preference applies to pages opened without tree_roots
    if (this.#storedRootSet() === RootSet.ALL && this.#frameRootSet() !== RootSet.ALL) {
      this.#setRootSet(RootSet.ALL)
    }
    this.#reflect(this.#frameRootSet())
  }

  select (event) {
    this.#setRootSet(event.target.value === RootSet.ALL ? RootSet.ALL : RootSet.PREFERRED)
  }

  #setRootSet (rootSet) {
    const frame = document.getElementById(this.frameIdValue)
    const src = frame?.getAttribute('src')
    if (!src) {
      return
    }

    const url = new URL(src, document.location.origin)
    if (rootSet === RootSet.ALL) {
      url.searchParams.set(TREE_ROOTS_PARAM, rootSet)
    } else {
      url.searchParams.delete(TREE_ROOTS_PARAM)
    }

    // Keep the open class selected, else show the root list. Read it from the
    // page URL, kept current as the tree is browsed, not from the tree's active
    // node: each root list highlights its own first entry.
    url.searchParams.set('conceptid', this.#openConceptId() || TREE_ROOT_ID)

    this.#storeRootSet(rootSet)
    this.#reflect(rootSet)
    frame.setAttribute('src', url.pathname + url.search)
  }

  #openConceptId () {
    const id = new URL(window.location.href).searchParams.get('conceptid')
    return id === TREE_ROOT_ID ? null : id
  }

  #frameRootSet () {
    const src = document.getElementById(this.frameIdValue)?.getAttribute('src')
    if (!src) {
      return RootSet.PREFERRED
    }

    const rootSet = new URL(src, document.location.origin).searchParams.get(TREE_ROOTS_PARAM)
    return rootSet === RootSet.ALL ? RootSet.ALL : RootSet.PREFERRED
  }

  #reflect (rootSet) {
    if (!this.hasPreferredTarget || !this.hasAllTarget) {
      return
    }

    this.preferredTarget.checked = rootSet === RootSet.PREFERRED
    this.allTarget.checked = rootSet === RootSet.ALL
  }

  get #storageKey () {
    return STORAGE_PREFIX + this.ontologyValue
  }

  // localStorage throws when disabled (private mode): the choice then works
  // for this page only
  #storedRootSet () {
    try {
      return window.localStorage.getItem(this.#storageKey)
    } catch {
      return null
    }
  }

  #storeRootSet (rootSet) {
    try {
      if (rootSet === RootSet.ALL) {
        window.localStorage.setItem(this.#storageKey, rootSet)
      } else {
        window.localStorage.removeItem(this.#storageKey)
      }
    } catch {
      // not remembered, see #storedRootSet
    }
  }
}
