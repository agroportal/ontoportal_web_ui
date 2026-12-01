import {Controller} from "@hotwired/stimulus"
import {useBioportalAutoComplete} from "../mixins/useBioportalAutoComplete";
// Connects to data-controller="ontoportal-autocomplete"
export default class extends Controller {
    static  values = {
        objectTypes: String, default: 'class',
        ontologyAcronym: String
    }

    connect() {
        jQuery(document).ready(() => {
            useBioportalAutoComplete(this.element, "/search/json_search/" + this.ontologyAcronymValue,{
                extraParams: {objecttypes: this.objectTypesValue, lang: 'all'},
                selectFirst: true,
                lineSeparator: "~!~",
                matchSubset: 0,
                minChars: 1,
                maxItemsToShow: 25,
                onFindValue:  this.onFindValue.bind(this),
                onItemSelect:  this.onItemSelect.bind(this),
                formatItem: this.#formatItem.bind(this)
            })
        })
    }

    onFindValue(li){
        throw new Error('You have to implement the method');
    }

    onItemSelect(li){
        throw new Error('You have to implement the method');
    }

    #formatItem(row) {
        let specials = /[.*+?|()\[\]{}\\]/g;
        let keywords = this.element.value.trim().replace(specials, "\\$&").split(' ').join('|');
        let regex = new RegExp('(' + keywords + ')', 'gi');
        let matchType = "";
        if (typeof row[2] !== "undefined" && row[2] !== "") {
            matchType = " <span style='font-size:9px;color:blue;'>(" + row[2] + ")</span>";
        }

        // Work on a copy: the autocomplete formats the same cached row again while typing
        let label = row[0];
        if (label.match(regex) == null) {
            let contents = row[6].split("\t");
            let synonym = contents[0] || "";
            synonym = synonym.split(";");
            let matchSynonym = jQuery.grep(synonym, function (e) {
                return e.match(regex) != null;
            });
            if (matchSynonym.length !== 0) {
                label = label + " (synonym: " + matchSynonym.join(" ") + ")";
            }
        }
        // Cleanup obsolete class tag before markup for search keywords.
        let obsolete_prefix = "";
        let obsolete_suffix = "";

        if (label.indexOf("[obsolete]") !== -1) {
            label = label.replace("[obsolete]", "");
            obsolete_prefix = "<span class='obsolete_class' title='obsolete class'>";
            obsolete_suffix = "</span>";
        }

        // Markup the search keywords.
        let row0_markup = label.replace(regex, "<b><span style='color:#006600;'>$1</span></b>");
        return obsolete_prefix + row0_markup + matchType + obsolete_suffix;
    }


}
