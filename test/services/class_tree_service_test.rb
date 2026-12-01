# frozen_string_literal: true

require 'test_helper'
require 'minitest/mock'

class ClassTreeServiceTest < ActiveSupport::TestCase
  RootSet = ClassTreeService::RootSet
  PathMode = ClassTreeService::PathMode
  SERVER_ERROR = 'Problem retrieving: 500 Internal Server Error'

  setup do
    @top = cls('top')
    @declared = %w[anatomical_entity life_cycle temporal_boundary].map { |id| cls(id) }
    @selected = cls('selected')
    @expanded = cls('anatomical_entity', children: [@selected])
    @structural = [cls('top', children: [@expanded, cls('temporal_boundary')])]
  end

  # Parent paths

  test 'merges every parent path into one tree' do
    a, b, c, x = %w[a b c x].map { |id| cls(id) }

    tree = LinkedData::Client::HTTP.stub(:get, [[a, b, x], [a, c, x]]) do
      paths_service.tree_to(x)
    end

    assert_equal ['a'], tree.map(&:id)
    assert_equal %w[b c], tree.first.children.map(&:id)
    assert(tree.first.children.all? { |branch| branch.children.map(&:id) == ['x'] })
    refute tree.first.children.first.children.first.hasChildren
    assert_empty a.children, 'Merging must not mutate the source classes'
  end

  test 'paths start at the tree roots' do
    entity, x = cls('entity'), cls('x')

    tree = LinkedData::Client::HTTP.stub(:get, [[entity, @top, x]]) do
      paths_service.tree_to(x)
    end

    assert_equal ['top'], tree.map(&:id)
  end

  test 'a selected root needs no ancestor request' do
    unexpected = ->(*, **) { flunk 'A root already is a complete path' }

    tree = LinkedData::Client::HTTP.stub(:get, unexpected) do
      paths_service.tree_to(@top)
    end

    assert_equal ['top'], tree.map(&:id)
    assert @top.hasChildren, 'Building the paths tree must not mutate the source class'
  end

  # AgroPortal prod answers 500 to paths_to_root on SKOS; the client raises a
  # bare Exception for it
  test 'walks the parents when paths_to_root answers 5xx' do
    with_parents(@selected => [@top]) do
      tree = LinkedData::Client::HTTP.stub(:get, ->(*, **) { raise Exception, SERVER_ERROR }) do
        paths_service.tree_to(@selected)
      end

      assert_equal ['top'], tree.map(&:id)
      assert_equal ['selected'], tree.first.children.map(&:id)
    end
  end

  test 'walks the parents when paths_to_root fails' do
    with_parents(@selected => [@top]) do
      tree = LinkedData::Client::HTTP.stub(:get, ->(*, **) { raise StandardError }) do
        paths_service.tree_to(@selected)
      end

      assert_equal ['top'], tree.map(&:id)
    end
  end

  test 'a parent cycle ends the path' do
    a, b = cls('a'), cls('b')

    with_parents(a => [b], b => [a]) do
      tree = LinkedData::Client::HTTP.stub(:get, []) do
        paths_service.tree_to(a)
      end

      # a > b > a: the second a ends the walk
      assert_equal ['a'], tree.map(&:id)
      assert_equal ['b'], tree.first.children.map(&:id)
      assert_equal ['a'], tree.first.children.first.children.map(&:id)
      refute tree.first.children.first.children.first.hasChildren
    end
  end

  test 'a failing parents request keeps the class alone' do
    failing = Object.new
    failing.define_singleton_method(:parents) { raise Exception, SERVER_ERROR }

    tree = LinkedData::Client::HTTP.stub(:get, ->(*, **) { raise Exception, SERVER_ERROR }) do
      @selected.stub(:explore, failing) do
        paths_service.tree_to(@selected)
      end
    end

    assert_equal ['selected'], tree.map(&:id)
  end

  test 'paths requests let Interrupt and SystemExit through' do
    [Interrupt, SystemExit].each do |error_class|
      LinkedData::Client::HTTP.stub(:get, ->(*, **) { raise error_class }) do
        assert_raises(error_class) { paths_service.tree_to(@selected) }
      end
    end
  end

  # Declared roots

  test 'starts at the declared roots' do
    assert_equal @declared.map(&:id), service.roots.map(&:id)
    assert_equal ['top'], service(root_set: RootSet::ALL).roots.map(&:id)
  end

  test 're-roots the selected class at its declared root and lists the others' do
    tree = with_tree { service.tree_to(@selected) }

    assert_equal @declared.map(&:id).sort, tree.map(&:id).sort
    assert_same @expanded, tree.find { |root| root.id == @expanded.id }

    collapsed = tree.find { |root| root.id == 'life_cycle' }
    assert_empty collapsed.children
    assert collapsed.hasChildren, 'Collapsed roots must stay expandable'
    refute_same @declared[1], collapsed, 'Listing roots must not mutate the resolved classes'
  end

  test 'all roots shows the structural tree' do
    tree = with_tree { service(root_set: RootSet::ALL).tree_to(@selected) }

    assert_equal @structural, tree
  end

  test 'a class above every declared root keeps its path' do
    @structural = [cls('upper_class')]
    tree = with_tree { service.tree_to(@selected) }

    assert_equal @structural, tree
  end

  test 'parent paths mode lists no unrelated declared roots' do
    tree = LinkedData::Client::HTTP.stub(:get, [[@top, @expanded, @selected]]) do
      service(path_mode: PathMode::ALL).tree_to(@selected)
    end

    assert_equal ['anatomical_entity'], tree.map(&:id)
  end

  test 'SKOS ignores declared roots' do
    skos = submission(language: ClassTreeService::SKOS)

    refute ClassTreeService.declares_roots?(skos)
    assert_equal ['top'], service(skos).roots.map(&:id)
  end

  test 'ontologies without declared roots keep their structural tree' do
    plain = submission(root_terms: [])
    tree = with_tree { service(plain).tree_to(@selected) }

    refute ClassTreeService.declares_roots?(plain)
    assert_equal @structural, tree
  end

  private

  def cls(id, children: [])
    LinkedData::Client::Models::Class.new(values: {
      id: id, prefLabel: id, children: children, hasChildren: true,
      links: { 'self' => "http://api.test/classes/#{id}" }
    })
  end

  # Declares @declared as its IAO:0000700 roots unless told otherwise
  def submission(language: 'OWL', root_terms: @declared.map(&:id))
    OpenStruct.new(hasOntologyLanguage: language, hasOntologyRootTerm: root_terms)
  end

  def service(sub = submission, root_set: RootSet::PREFERRED, path_mode: PathMode::SINGLE)
    ClassTreeService.new(ontology, sub, lang: 'en', concept_schemes: nil, root_set: root_set, path_mode: path_mode)
  end

  # Parent paths over the structural roots [top]
  def paths_service
    service(root_set: RootSet::ALL, path_mode: PathMode::ALL)
  end

  # roots => [top]; single_class resolves the declared roots
  def ontology
    top = @top
    declared = @declared.index_by(&:id)
    explore = Object.new
    explore.define_singleton_method(:roots) { |**| [top] }
    explore.define_singleton_method(:single_class) { |_params, id| declared[id] }
    OpenStruct.new(explore: explore)
  end

  # concept.explore.tree => @structural
  def with_tree(&block)
    explore = Object.new
    structural = @structural
    explore.define_singleton_method(:tree) { |**| structural }
    @selected.stub(:explore, explore, &block)
  end

  # concept.explore.parents => parents[concept]
  def with_parents(parents)
    parents.each do |concept, list|
      explore = Object.new
      explore.define_singleton_method(:parents) { list }
      concept.define_singleton_method(:explore) { explore }
    end
    yield
  end
end
