# frozen_string_literal: true

require 'test_helper'

class ConceptsHelperTest < ActionView::TestCase
  include ConceptsHelper

  test 'the Graph tab follows the ENTITY_GRAPH flag' do
    Flipper.disable(ENTITY_GRAPH_FEATURE)
    refute entity_graph_enabled?

    Flipper.enable(ENTITY_GRAPH_FEATURE)
    assert entity_graph_enabled?
  end

  # A double-clicked graph node reloads the page on the clicked class
  test 'a graph node link opens the class on its Graph tab' do
    refute entity_graph_view?

    params[:view] = ENTITY_GRAPH_VIEW
    assert entity_graph_view?

    Flipper.disable(ENTITY_GRAPH_FEATURE)
    refute entity_graph_view?
  end

  test 'graph node links keep the page language' do
    assert_equal '/ontologies/PO?p=classes&view=concept-graph&language=FR', entity_graph_class_url('PO', 'FR')
  end

  test 'the tree frame carries the tree modes' do
    assert_equal '', tree_mode_query

    params[:tree_mode] = 'paths'
    params[:tree_roots] = 'full'
    assert_equal '&tree_mode=paths&tree_roots=full', tree_mode_query
  end

  test 'a first visit to an ontology with declared roots opens its root list' do
    concept = OpenStruct.new(id: 'http://example.org/first_root')
    declaring = OpenStruct.new(hasOntologyLanguage: 'OWL', hasOntologyRootTerm: [concept.id])

    assert_equal 'root', tree_start_id(concept, declaring)
    assert_equal concept.id, tree_start_id(concept, OpenStruct.new(hasOntologyRootTerm: []))

    params[:tree_roots] = 'full'
    assert_equal concept.id, tree_start_id(concept, declaring)

    params.delete(:tree_roots)
    params[:conceptid] = concept.id
    assert_equal concept.id, tree_start_id(concept, declaring)
  end
end
