# frozen_string_literal: true

require 'test_helper'

# The sections of the ontology admin page that edit properties of the latest
# submission, moved from the edit page: object description properties, settings
class OntologyAdminSubmissionPropertiesTest < ActionView::TestCase
  PAGE = '/ontologies/STY/administration'
  PARTIAL = 'ontologies/admin/submission_properties'

  setup do
    @ontology = OpenStruct.new(acronym: 'STY')
  end

  test 'edits the object description properties of the latest submission' do
    render_section(:object_description, %w[prefLabelProperty synonymProperty], submission_id: 2)

    form = "turbo-frame#object_description form[action='#{PAGE}/object_description']"
    assert_select "#{form} input[name=_method][value=patch]"
    assert_select "#{form} input[name=submission_id][value='2']"
    # The inputs of the edit page, for the properties of the section only
    inputs = css_select("#{form} turbo-frame#object_description_inputs").first
    assert_equal '/ontologies/STY/submissions/2/edit_properties?container_id=object_description_inputs&properties=prefLabelProperty%2CsynonymProperty',
                 inputs['src']
  end

  test 'edits the settings of the latest submission' do
    render_section(:settings, %w[hasOntologyRootTerm obsoleteParent], submission_id: 2)

    form = "turbo-frame#settings form[action='#{PAGE}/settings']"
    assert_select 'turbo-frame#settings h2.card_title', text: 'Settings'
    assert_select "#{form} input[name=submission_id][value='2']"
    inputs = css_select("#{form} turbo-frame#settings_inputs").first
    assert_equal '/ontologies/STY/submissions/2/edit_properties?container_id=settings_inputs&properties=hasOntologyRootTerm%2CobsoleteParent',
                 inputs['src']
  end

  test 'says when the ontology has no submission yet' do
    render_section(:settings, %w[hasOntologyRootTerm], submission_id: nil)

    assert_select 'turbo-frame#settings p', text: 'STY has no submission yet.'
    assert_select 'form', count: 0
  end

  private

  def render_section(section, attributes, submission_id:)
    render partial: PARTIAL, locals: { section: section, attributes: attributes, submission_id: submission_id,
                                       url: "#{PAGE}/#{section}" }
  end
end
