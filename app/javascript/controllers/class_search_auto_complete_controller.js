import OntoportalAutocompleteController from "./ontoportal_autocomplete_controller";

// Tree frame params set by tree-paths-toggle and tree-roots-toggle
const TREE_MODE_PARAMS = ["tree_mode", "tree_roots"]

// Connects to data-controller="class-search"
export default class extends OntoportalAutocompleteController {
    static values = {
        spinnerSrc: String,
        language: String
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
            Turbo.visit("/ontologies/" + jQuery(document).data().bp.ontology.acronym + "/?p=classes&conceptid=" + encodeURIComponent(sValue) + "&jump_to_nav=true&language=" + encodeURIComponent(this.languageValue) + this.#treeModeQuery())
        }
    }

    // The tree frame's modes (parent paths, all roots), so the full page visit
    // keeps them. Example: "&tree_mode=paths&tree_roots=full"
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
