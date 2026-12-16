# frozen_string_literal: true

require 'test_helper'

class SubmissionStatusComponentTest < ViewComponent::TestCase
  # As TAX's owl:versionInfo: its whole changelog
  CHANGELOG = "v2.0.0 - Changes:\n- <b>New</b> classes\n- Renamed properties"

  def version_cell(version)
    ontology = OpenStruct.new(acronym: 'TAX', summaryOnly: false)
    submission = OpenStruct.new(version: version, submissionStatus: %w[RDF RDF_LABELS], ontology: ontology)
    render_inline(SubmissionStatusComponent.new(submission, true)).at_css('.submission-status p')
  end

  test 'shows a short version in full, with no tooltip' do
    cell = version_cell('1.0')

    assert_equal '1.0', cell.text
    # Haml renders a nil title as title=''; the tooltip controller skips it
    assert_empty cell['title'].to_s
  end

  test 'shows the first line of a multi-line version' do
    assert_equal 'v2.0.0 - Changes:', version_cell(CHANGELOG).text
  end

  test 'cuts a long version' do
    cell = version_cell('Version 3.1 (2018-06-06) created by INRA - MISTEA - LEPSE')

    assert_operator cell.text.length, :<=, SubmissionStatusComponent::MAX_VERSION_LENGTH
    assert cell.text.end_with?('...'), cell.text
  end

  # The tooltip renders its text as HTML: line breaks become <br>, the rest is escaped
  test 'shows the full version in a tooltip' do
    expected = 'v2.0.0 - Changes:<br>- &lt;b&gt;New&lt;/b&gt; classes<br>- Renamed properties'

    assert_equal expected, version_cell(CHANGELOG)['title']
  end
end
