# frozen_string_literal: true

require 'test_helper'

class SubmissionStatusComponentTest < ViewComponent::TestCase
  # As TAX's owl:versionInfo: its whole changelog
  CHANGELOG = "v2.0.0 - Changes:\n- New classes\n- Renamed properties"

  def version_cell(version)
    ontology = OpenStruct.new(acronym: 'TAX', summaryOnly: false)
    submission = OpenStruct.new(version: version, submissionStatus: %w[RDF RDF_LABELS], ontology: ontology)
    render_inline(SubmissionStatusComponent.new(submission, true)).at_css('.submission-status')
  end

  # The cell clamps it: see more shows the rest
  test 'renders the whole version with a see more toggle' do
    cell = version_cell(CHANGELOG)

    assert_equal CHANGELOG, cell.at_css('.text-content').text.strip
    assert_equal I18n.t('components.see_more'), cell.at_css('.see_more_text').text.strip
  end

  test 'links the latest version to its ontology' do
    assert_equal '/ontologies/TAX', version_cell('1.0').at_css('.text-content a')['href']
  end
end
