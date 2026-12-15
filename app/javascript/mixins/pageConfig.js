// Page data the layout emits as JSON (layouts/_page_config.html.erb)
const PAGE_CONFIG_ID = 'page-config';

// Parsed on each call: a Turbo Drive visit swaps <body>, element included.
// Example: pageConfig().ontology.acronym
export function pageConfig() {
  return JSON.parse(document.getElementById(PAGE_CONFIG_ID).textContent);
}
