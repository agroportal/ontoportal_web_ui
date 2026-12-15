# frozen_string_literal: true

require 'application_system_test_case'

# The link button of a class (portals with PURLs on) opens a modal with
# the class's permanent link
class ClassPermalinkTest < ApplicationSystemTestCase
  # STY ids are PURLs already: the class's permanent link is its id
  PHYSICAL_OBJECT_URI = 'http://purl.bioontology.org/ontology/STY/T072'
  PURL_FIELD = 'purl_input'

  setup do
    WebMock.disable!
    @purl_enabled = $PURL_ENABLED
    $PURL_ENABLED = true
  end

  teardown do
    $PURL_ENABLED = @purl_enabled
  end

  test 'the permalink modal shows the class PURL' do
    visit "/ontologies/STY?p=classes&conceptid=#{CGI.escape(PHYSICAL_OBJECT_URI)}"
    click_still('a.class-permalink')

    # Filled once the modal is shown, after its fade
    assert_field PURL_FIELD, with: PHYSICAL_OBJECT_URI
  end
end
