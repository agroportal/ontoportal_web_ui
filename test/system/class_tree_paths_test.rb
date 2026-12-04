# frozen_string_literal: true

require 'application_system_test_case'

# "Show parent paths" toggle of the Classes tab tree
class ClassTreePathsTest < ApplicationSystemTestCase
  STY_PATH = '/ontologies/STY'

  # STY: Entity (T071) is a root, Physical Object (T072) its child
  ENTITY = 'Entity'
  ENTITY_ID = 'T071'
  PHYSICAL_OBJECT = 'Physical Object'
  PHYSICAL_OBJECT_ID = 'T072'

  PATHS_MODE = 'tree_mode=paths'
  TOGGLE = '.tree-paths-toggle'
  TREE = '#concepts_tree_view'
  # Sub-trees reuse the frame id, without a src
  TREE_FRAME = 'turbo-frame#concepts_tree_view[src]'
  TREE_LOAD_WAIT_S = 20

  setup do
    WebMock.disable!
  end

  test 'parent paths follow the class selected in the tree' do
    # Classes opened from the summary, on Entity
    visit STY_PATH
    click_link 'Classes'
    assert_tree_frame "[src*='#{ENTITY_ID}']"

    # Paths of Physical Object: Entity > Physical Object
    find("#{TREE} ##{ENTITY_ID}_open_link a").click
    find("#{TREE} a.tree-link", text: PHYSICAL_OBJECT).click
    find(TOGGLE).click
    assert_tree_frame "[src*='#{PATHS_MODE}'][src*='#{PHYSICAL_OBJECT_ID}']"

    # Selecting Entity rebuilds the tree around it, still in paths mode
    find("#{TREE} a.tree-link", exact_text: ENTITY).click
    assert_tree_frame "[src*='#{PATHS_MODE}'][src*='#{ENTITY_ID}']"
    assert_selector "#{TOGGLE}[aria-pressed='true']"
  end

  private

  def assert_tree_frame(attributes)
    assert_selector "#{TREE_FRAME}[complete]#{attributes}", visible: :all, wait: TREE_LOAD_WAIT_S
  end
end
