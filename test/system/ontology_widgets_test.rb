# frozen_string_literal: true

require 'application_system_test_case'

# Tree widget demo of the Widgets tab
class OntologyWidgetsTest < ApplicationSystemTestCase
  WIDGETS_PATH = '/ontologies/STY?p=widgets'

  # The widget classes each node once it lays the tree out:
  # folder-open, folder-close or doc, with a -last suffix on the last one
  LAID_OUT_NODE = '#widget_tree li[class^="folder-"], #widget_tree li[class^="doc"]'
  TREE_LOAD_WAIT_S = 20

  setup do
    WebMock.disable!

    # The widget loads jquery.ncbo.autocomplete.js from $UI_URL before it
    # draws the tree: point it at the test server
    @ui_url = $UI_URL
    $UI_URL = "http://#{Socket.gethostname}:#{Capybara.current_session.server.port}"
  end

  teardown do
    $UI_URL = @ui_url
  end

  test 'the tree widget lays out its classes' do
    visit WIDGETS_PATH

    assert_selector LAID_OUT_NODE, wait: TREE_LOAD_WAIT_S
  end
end
