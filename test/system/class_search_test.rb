# frozen_string_literal: true

require 'application_system_test_case'

# Class searches over /search/json_search: the Classes tab Jump To and the
# class picker of the mapping form
class ClassSearchTest < ApplicationSystemTestCase
  STY_URI = 'http://purl.bioontology.org/ontology/STY'
  ENTITY = 'Entity'
  ENTITY_URI = "#{STY_URI}/T071"
  PHYSICAL_OBJECT = 'Physical Object'
  PHYSICAL_OBJECT_URI = "#{STY_URI}/T072"

  JUMP_TO = '#search_box-ts-control'
  PICKER = '#map_to-ts-control'
  # What a user clicks: the input hides once a class is picked
  PICKER_FIELD = ".ts-control:has(#{PICKER})"
  RESULT = '.ts-dropdown .option'
  NEW_MAPPING = '#new_mapping_btn'

  # Searches hit the local API
  SEARCH_WAIT_S = 20

  setup do
    WebMock.disable!
  end

  test 'Enter in Jump To opens the first class found' do
    visit '/ontologies/STY?p=classes'

    find(JUMP_TO).send_keys(PHYSICAL_OBJECT)
    assert_selector RESULT, text: PHYSICAL_OBJECT, wait: SEARCH_WAIT_S
    find(JUMP_TO).send_keys(:enter)

    assert_current_path(/conceptid=#{Regexp.escape(CGI.escape(PHYSICAL_OBJECT_URI))}/)
  end

  test 'Jump To takes no other pick while the class page loads' do
    visit '/ontologies/STY?p=classes'

    find(JUMP_TO).send_keys(PHYSICAL_OBJECT)
    assert_selector RESULT, text: PHYSICAL_OBJECT, wait: SEARCH_WAIT_S

    # Pick and read the state in one script: the class page replaces this one next
    assert page.evaluate_script(<<~JS)
      (() => {
        const select = document.getElementById('search_box').tomselect
        select.addItem(Object.keys(select.options)[0])
        return select.isDisabled
      })()
    JS
  end

  test 'the mapping class picker fills the target fields' do
    login_in_as(fixtures(:users)[:john])
    open_new_mapping_form

    find(PICKER).send_keys(ENTITY)
    find(RESULT, text: /\A#{ENTITY}\b/, match: :first, wait: SEARCH_WAIT_S).click

    # No caret left in the field once a class is picked
    assert_no_selector "#{PICKER}:focus"
    assert_equal ENTITY_URI, find_field('map_to_bioportal_full_id', type: :hidden).value
    assert_equal 'STY', find_field('map_to_bioportal_ontology_id', type: :hidden).value
    assert_selector "turbo-frame#concept_details[src*='#{CGI.escape(ENTITY_URI)}']"

    # A new search lists only its own results, not the picked class
    find(PICKER_FIELD).click
    find(PICKER).send_keys(PHYSICAL_OBJECT)
    assert_selector RESULT, text: /\A#{PHYSICAL_OBJECT}\b/, wait: SEARCH_WAIT_S
    assert_no_selector RESULT, text: /\A#{ENTITY}\b/
  end

  private

  # The form opens in a modal from the Mappings tab of Physical Object
  def open_new_mapping_form
    visit "/ontologies/STY?p=classes&conceptid=#{CGI.escape(PHYSICAL_OBJECT_URI)}"
    find('a', text: /\AMappings \(/).click
    find(NEW_MAPPING, wait: SEARCH_WAIT_S).click
    assert_selector PICKER, wait: SEARCH_WAIT_S
  end
end
