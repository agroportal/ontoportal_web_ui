import { useTomSelect } from "./useTomSelect"

// json_search answers plain text, one class per row, e.g.
// "Leaf [obsolete]|http://purl.obolibrary.org/obo/PO_0025034||PO|...|blade;lamina|A+leaf+is...~!~"
// Searching several ontologies adds two columns before the definition, kept last
const ROW_SEPARATOR = "~!~"
const FIELD_SEPARATOR = "|"
const SYNONYM_SEPARATOR = ";"
const OBSOLETE_TAG = "[obsolete]"

// Row columns
const LABEL = 0
const ID = 1
const ONTOLOGY = 3
const SYNONYMS = 6

// Class search over /search/json_search, drawn by tom-select.
// renderOption and onSelect get a class: { label, obsolete, id, ontology, synonyms, definition }
export function useBioportalAutoComplete(element, url, { params, minChars, maxOptions, renderOption, onSelect }) {
    return useTomSelect(element, {
        maxItems: 1,
        maxOptions: maxOptions,
        valueField: "key",
        labelField: "label",
        searchField: [],
        wrapperClass: "ts-wrapper class-search",

        // The server matches labels and synonyms: keep all it sends
        score: () => () => 1,
        // clearOptions() keeps the picked class: list it under no other query
        hideSelected: true,
        shouldLoad: (query) => query.length >= minChars,
        load: function (query, callback) {
            this.clearOptions()
            fetch(url + "?" + new URLSearchParams({ q: query, ...params }))
                .then(response => response.text())
                // An earlier query can answer last: drop it
                .then(text => callback(query === this.inputValue() ? parseClasses(text) : []))
                .catch(() => callback())
        },

        render: {
            option: renderOption,
            // The app's spinner (LoaderComponent small), not tom-select's ring
            loading: () => "<div class='d-flex justify-content-center p-2'><div class='spinner-border spinner-border-sm' role='status'></div></div>"
        },
        onItemAdd: function (key) {
            // Picked: no caret left to type in, until the next click
            this.blur()
            onSelect(this.options[key])
        }
    })
}

function parseClasses(text) {
    return text.split(ROW_SEPARATOR)
        .filter(row => row.trim())
        .map(row => parseClass(row.trim().split(FIELD_SEPARATOR)))
}

// Keyed by ontology too: a class URI can come from several ontologies
function parseClass(fields) {
    return {
        key: fields[ONTOLOGY] + " " + fields[ID],
        label: fields[LABEL].replace(OBSOLETE_TAG, "").trim(),
        obsolete: fields[LABEL].includes(OBSOLETE_TAG),
        id: fields[ID],
        ontology: fields[ONTOLOGY],
        synonyms: fields[SYNONYMS] ? fields[SYNONYMS].split(SYNONYM_SEPARATOR) : [],
        // CGI.escape'd: "+" for spaces
        definition: decodeURIComponent(fields.at(-1).replace(/\+/g, " "))
    }
}
