import OntoportalAutocompleteController from "./ontoportal_autocomplete_controller";
import { pageConfig } from '../mixins/pageConfig';

// Tree frame params set by tree-roots-toggle. Parent paths start off on
// each class.
const TREE_MODE_PARAMS = ["tree_roots"]

// Connects to data-controller="class-search"
export default class extends OntoportalAutocompleteController {
    static values = {
        spinnerSrc: String,
        language: String
    }
    connect() {
        super.connect()
        window.addEventListener("pageshow", this.#unlock)
    }

    disconnect() {
        window.removeEventListener("pageshow", this.#unlock)
        super.disconnect()
    }

    onSelect(cls) {
        // One pick per page load: a second would cancel the first's
        this.select.disable()

        // Full page load, as with Turbo Drive off: a Turbo visit re-runs
        // the bundle from <body>, so every controller would connect twice
        window.location.assign("/ontologies/" + pageConfig().ontology.acronym + "/?p=classes&conceptid=" + encodeURIComponent(cls.id) + "&jump_to_nav=true&language=" + encodeURIComponent(this.languageValue) + this.#treeModeQuery())
    }

    // Back can restore this page from the bfcache, still locked
    #unlock = (event) => {
        if (event.persisted) {
            this.select.enable()
        }
    }

    // The tree frame's root set, so the full page visit keeps it.
    // Example: "&tree_roots=full"
    #treeModeQuery() {
        const src = document.getElementById("concepts_tree_view")?.getAttribute("src")
        if (!src) {
            return ""
        }

        const frameParams = new URL(src, document.location.origin).searchParams
        return TREE_MODE_PARAMS
            .filter(name => frameParams.has(name))
            .map(name => "&" + name + "=" + encodeURIComponent(frameParams.get(name)))
            .join("")
    }
}
