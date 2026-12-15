# frozen_string_literal: true

require 'application_system_test_case'

# Yasr draws SPARQL results with its own DataTables 1.10, under the app's
# DataTables 2 stylesheet. No endpoint answers in tests: Yasr gets a fake
# result directly.
class SparqlResultsTest < ApplicationSystemTestCase
  ROWS = 30

  setup do
    @endpoint = $SPARQL_ENDPOINT_URL
    $SPARQL_ENDPOINT_URL = 'http://localhost:8890/sparql'
  end

  teardown do
    $SPARQL_ENDPOINT_URL = @endpoint
  end

  test 'row numbers fit in their column' do
    visit sparql_endpoint_path
    show_fake_results

    assert_selector '.yasr table.dataTable tbody tr', count: ROWS
    assert_empty clipped_row_numbers
  end

  private

  # Waits for the sample query tabs, which replace the first tab
  def show_fake_results
    assert_selector '[role="tab"]', text: 'Sample query'

    page.execute_script(<<~JS, ROWS)
      const element = document.querySelector('[data-controller~="sparql"]')
      const yasr = window.Stimulus.getControllerForElementAndIdentifier(element, 'sparql').yasgui.getTab().getYasr()
      const bindings = Array.from({ length: arguments[0] }, (_, i) => ({ label: { type: 'literal', value: `label ${i}` } }))

      yasr.setResponse({
        data: JSON.stringify({ head: { vars: ['label'] }, results: { bindings } }),
        contentType: 'application/sparql-results+json',
        status: 200,
        executionTime: 5
      })
      yasr.selectPlugin('table')
    JS
  end

  # e.g. "12" squeezed into a cell sized for "1"
  def clipped_row_numbers
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll('.yasr table.dataTable tbody td:first-child')]
        .filter(td => td.scrollWidth > td.clientWidth)
        .map(td => td.textContent)
    JS
  end
end
