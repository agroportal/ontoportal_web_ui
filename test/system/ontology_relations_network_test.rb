require "application_system_test_case"

class OntologyRelationsNetworkTest < ApplicationSystemTestCase
  # Two relations: the filter drops one and still has a network to draw
  RELATIONS = {
    useImports: ['https://imported.example.org/ontology'],
    ontologyRelatedTo: ['https://related.example.org/ontology']
  }.freeze
  FILTERED_RELATION = 'omv:useImports'

  FULLSCREEN = '.active-fullscreen'

  # Network height outside full screen, as the view sets it
  NETWORK_HEIGHT = 465

  setup do
    WebMock.disable!
    @user = create_user(fixtures(:users)[:john])
    @ontology = fixtures(:ontologies)[:ontology1]
    @ontology[:administeredBy] = [@user.username]

    submission = fixtures(:submissions)[:submission1]
    submission[:isRemote] = '1'
    RELATIONS.each { |relation, targets| submission[relation] = targets }
    create_ontology(@ontology, submission)

    visit ontology_path(@ontology.acronym)
    assert_selector '#fullscreen-button'
  end

  teardown do
    delete_ontologies([@ontology])
    delete_user(@user)
  end

  test "go full screen after filtering the network" do
    filter_out FILTERED_RELATION

    toggle_fullscreen
    assert_selector FULLSCREEN
  end

  test "keep the network height after leaving full screen" do
    toggle_fullscreen
    assert_selector FULLSCREEN
    toggle_fullscreen
    assert_no_selector FULLSCREEN

    # The redraw sizes the network from its container
    filter_out FILTERED_RELATION
    assert_equal NETWORK_HEIGHT, network_height
  end

  private

  def toggle_fullscreen
    find('#fullscreen-button').click
  end

  # Remove a relation from "Filter network": the network redraws without it
  def filter_out(relation)
    click_on I18n.t('landscape.filter_network')

    item = "#ontologyRelations .item[data-value='#{relation}']"
    find("#{item} .remove").click
    assert_no_selector item
  end

  def network_height
    evaluate_script("document.getElementById('networkContainer').clientHeight")
  end
end
