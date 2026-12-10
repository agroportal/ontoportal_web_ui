import OntoportalAutocompleteController from "./ontoportal_autocomplete_controller";
import { pageConfig } from '../mixins/pageConfig';

// Tree frame params set by tree-roots-toggle. Parent paths start off on
// each class.
const TREE_MODE_PARAMS = ["tree_roots"]

// Connects to data-controller="class-search"
export default class extends OntoportalAutocompleteController {
    static values = {
        spinnerSrc: String
    }
    connect() {
        super.connect()
    }

    onFindValue(li) {
        if (li == null) {
            // No result found
            // TODO in this case show a message to redirect to the global search page
            return
        }

        // Appropriate value selected
        if (li.extra) {
            let sValue = jQuery("#jump_to_concept_id").val()
            // Full page load, as with Turbo Drive off: a Turbo visit re-runs
            // the bundle from <body>, so every controller would connect twice
            window.location.assign("/ontologies/" + pageConfig().ontology.acronym + "/?p=classes&conceptid=" + encodeURIComponent(sValue) + "&jump_to_nav=true" + this.#treeModeQuery())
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

    onItemSelect(li) {
        jQuery("#jump_to_concept_id").val(li.extra[0]);
        this.onFindValue(li);
    }
}
