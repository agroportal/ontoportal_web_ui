# frozen_string_literal: true

require 'application_system_test_case'

# The new mapping form, opened from the Mappings tab of a class
class MappingFormTest < ApplicationSystemTestCase
  PHYSICAL_OBJECT_URI = 'http://purl.bioontology.org/ontology/STY/T072'
  NEW_MAPPING = '#new_mapping_btn'
  INTERNAL_FORM = '#internal_form'
  INTERPORTAL_FORM = '#interportal_form'
  EXTERNAL_FORM = '#external_form'

  # The tab and the form load from the local API
  LOAD_WAIT_S = 20

  setup do
    WebMock.disable!
  end

  test 'the mapping type shows its own fields' do
    login_in_as(fixtures(:users)[:john])
    visit "/ontologies/STY?p=classes&conceptid=#{CGI.escape(PHYSICAL_OBJECT_URI)}"
    find('a', text: /\AMappings \(/).click
    find(NEW_MAPPING, wait: LOAD_WAIT_S).click
    assert_selector INTERNAL_FORM, wait: LOAD_WAIT_S
    assert_no_selector INTERPORTAL_FORM

    find('#external_form_radio').click
    assert_selector EXTERNAL_FORM
    assert_no_selector INTERNAL_FORM

    find('#interportal_form_radio').click
    assert_selector INTERPORTAL_FORM
    assert_no_selector EXTERNAL_FORM
  end
end
