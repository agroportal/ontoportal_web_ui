import {Controller} from "@hotwired/stimulus"
import {useBioportalAutoComplete} from "../mixins/useBioportalAutoComplete";
// Connects to data-controller="ontoportal-autocomplete"
export default class extends Controller {
    static  values = {
        objectTypes: String, default: 'class',
        ontologyAcronym: String
    }

    connect() {
        this.select = useBioportalAutoComplete(this.element, "/search/json_search/" + this.ontologyAcronymValue, {
            params: {objecttypes: this.objectTypesValue, lang: 'all'},
            minChars: 1,
            maxOptions: 25,
            renderOption: this.#renderOption.bind(this),
            onSelect: this.onSelect.bind(this)
        })
    }

    disconnect() {
        this.select.destroy()
    }

    onSelect(cls) {
        throw new Error('You have to implement the method');
    }

    // The label, with the synonyms that matched when it didn't.
    // Example: "Thinopyrum (synonym: wheatgrass)"
    #renderOption(cls, escape) {
        const words = this.select.inputValue().toLowerCase().split(' ').filter(word => word)
        const matches = (text) => words.some(word => text.toLowerCase().includes(word))

        let label = escape(cls.label)
        const synonyms = matches(cls.label) ? [] : cls.synonyms.filter(matches)
        if (synonyms.length > 0) {
            label += " (synonym: " + escape(synonyms.join(" ")) + ")"
        }

        if (cls.obsolete) {
            label = "<span class='obsolete_class' title='obsolete class'>" + label + "</span>"
        }
        return "<div>" + label + "</div>"
    }
}
