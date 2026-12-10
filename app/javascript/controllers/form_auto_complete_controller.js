import {Controller} from "@hotwired/stimulus"
import {useBioportalAutoComplete} from "../mixins/useBioportalAutoComplete";

// Connects to data-controller="form-auto-complete"
export default class extends Controller {
    static values = {
        ontologyId: String,
        targetProperty: String,
        includeDefinition: Boolean
    }

    connect() {
        if (this.ontologyIdValue === "all") {
            this.ontologyIdValue = "";
        }

        let html = "";

        const inputName = jQuery(this.element).attr('name');
        if (document.getElementById(inputName + "_bioportal_concept_id") == null)
            html += `<input type='hidden' name='${inputName}_bioportal_concept_id' id='${inputName}_bioportal_concept_id'>`;

        if (document.getElementById(inputName + "_bioportal_ontology_id") == null)
            html += `<input type='hidden' name='${inputName}_bioportal_ontology_id' id='${inputName}_bioportal_ontology_id'>`;

        if (document.getElementById(inputName + "_bioportal_full_id") == null)
            html += `<input type='hidden' name='${inputName}_bioportal_full_id' id='${inputName}_bioportal_full_id'>`;

        if (document.getElementById(inputName + "_bioportal_preferred_name") == null)
            html += `<input type='hidden' name='${inputName}_bioportal_preferred_name' id='${inputName}_bioportal_preferred_name'>`;

        jQuery(this.element).after(html);

        this.select = useBioportalAutoComplete(this.element, "/search/json_search/", {
            params: {target_property: this.targetPropertyValue, id: this.ontologyIdValue},
            minChars: 3,
            maxOptions: 20,
            renderOption: this.#renderOption.bind(this),
            onSelect: this.onSelect.bind(this)
        })
    }

    disconnect() {
        this.select.destroy()
    }

    // The label, its ontology when searching all, and its definition when asked
    #renderOption(cls, escape) {
        let label = escape(cls.label)
        if (cls.obsolete) {
            label = "<span class='obsolete_class' title='obsolete class'>" + label + "</span>"
        }

        let html = "<div>" + label
        if (this.ontologyIdValue === "") {
            html += " <small class='text-muted'>" + escape(cls.ontology) + "</small>"
        }
        if (this.includeDefinitionValue) {
            html += "<small class='d-block text-truncate text-muted'>" + escape(cls.definition) + "</small>"
        }
        return html + "</div>"
    }

    // tom-select owns the input value (the option key): the class goes to
    // the hidden fields
    onSelect(cls) {
        const input = this.element;
        const input_name = jQuery(input).attr('name')
        jQuery(`input[name="${input_name}_bioportal_concept_id"]`).val(cls.id);
        jQuery(`input[name="${input_name}_bioportal_ontology_id"]`).val(cls.ontology);
        jQuery(`input[name="${input_name}_bioportal_full_id"]`).val(cls.id);
        jQuery(`input[name="${input_name}_bioportal_preferred_name"]`).val(cls.label);
        this.#emitOnSelect()
    }

    #emitOnSelect() {
        this.element.dispatchEvent(new Event('selected'))
    }
}
