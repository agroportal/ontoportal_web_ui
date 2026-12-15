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
  SEARCH_BOX = '#search_box-ts-control'
  SEARCH_RESULT = '.ts-dropdown .option'
  TREE = '#concepts_tree_view'
  # Sub-trees reuse the frame id, without a src
  TREE_FRAME = 'turbo-frame#concepts_tree_view[src]'
  TREE_LOAD_WAIT_S = 20

  setup do
    WebMock.disable!
  end

  test 'parent paths turn off on another class' do
    open_paths_of_physical_object

    # Selecting Entity rebuilds its tree, parent paths off
    find("#{TREE} a.tree-link", exact_text: ENTITY).click
    assert_tree_frame "[src*='#{ENTITY_ID}']:not([src*='#{PATHS_MODE}'])"
    assert_selector "#{TOGGLE}[aria-pressed='false']"
  end

  test 'parent paths start off on a new visit' do
    open_paths_of_physical_object

    visit STY_PATH
    click_link 'Classes'
    assert_tree_frame ":not([src*='#{PATHS_MODE}'])"
    assert_selector "#{TOGGLE}[aria-pressed='false']"
  end

  test 'parent paths turn on after a jump from the search box' do
    visit STY_PATH
    click_link 'Classes'
    assert_tree_frame "[src*='#{ENTITY_ID}']"

    # The jump opens the Classes tab on Physical Object
    find(SEARCH_BOX).send_keys(PHYSICAL_OBJECT)
    find(SEARCH_RESULT, text: PHYSICAL_OBJECT).click
    assert_tree_frame "[src*='#{PHYSICAL_OBJECT_ID}']"

    find(TOGGLE).click
    assert_tree_frame "[src*='#{PATHS_MODE}'][src*='#{PHYSICAL_OBJECT_ID}']"
    assert_selector "#{TOGGLE}[aria-pressed='true']"
  end

  private

  # Classes opened from the summary, on Entity, then the paths of
  # Physical Object: Entity > Physical Object
  def open_paths_of_physical_object
    visit STY_PATH
    click_link 'Classes'
    assert_tree_frame "[src*='#{ENTITY_ID}']"

    find("#{TREE} ##{ENTITY_ID}_open_link a").click
    find("#{TREE} a.tree-link", text: PHYSICAL_OBJECT).click
    find(TOGGLE).click
    assert_tree_frame "[src*='#{PATHS_MODE}'][src*='#{PHYSICAL_OBJECT_ID}']"
  end

  def assert_tree_frame(attributes)
    assert_selector "#{TREE_FRAME}[complete]#{attributes}", visible: :all, wait: TREE_LOAD_WAIT_S
  end
end
