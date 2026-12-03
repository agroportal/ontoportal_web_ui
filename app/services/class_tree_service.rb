# frozen_string_literal: true

# Builds the Classes tab tree in the two modes ported from NCBO BioPortal
# (ncbo/bioportal_web_ui#540).
#
# Root set: start at the roots the ontology declares with IAO:0000700
# (submission hasOntologyRootTerm), hiding upper-ontology scaffolding.
#
#   RootSet::ALL                         RootSet::PREFERRED (AGRO)
#   entity                               agricultural process
#   └── process                          └── pest control process
#       └── planned process                  └── ...
#           └── agricultural process
#
# Path mode: show every parent path of the selected class X, merged into one
# tree, instead of the single path /tree returns.
#
#   paths_to_root                        PathMode::ALL
#   [A, B, X]                            A
#   [A, C, D, X]               ──▶       ├── B ── X
#                                        └── C ── D ── X
#
#   tree = ClassTreeService.new(ontology, submission, lang:, concept_schemes:,
#                               root_set:, path_mode:)
#   tree.roots             # => [Class] the tree's top level
#   tree.tree_to(concept)  # => [Class] top nodes, children nested down to concept
class ClassTreeService
  # Where the tree starts. Values are the `tree_roots` URL param.
  module RootSet
    PREFERRED = 'preferred'
    ALL = 'full'

    def self.parse(value)
      value.to_s == ALL ? ALL : PREFERRED
    end
  end

  # How many paths to the selected class the tree shows. Values are the
  # `tree_mode` URL param.
  module PathMode
    SINGLE = 'single'
    ALL = 'paths'

    def self.parse(value)
      value.to_s == ALL ? ALL : SINGLE
    end
  end

  TREE_INCLUDE = 'prefLabel,hasChildren,obsolete'
  SKOS = 'SKOS'
  # Bounds on the parents walk, so a cycle or a wide polyhierarchy can't blow up.
  MAX_PARENT_PATHS = 200
  MAX_PATH_DEPTH = 50

  # True when the submission declares IAO:0000700 roots. SKOS ontologies root at
  # skos:hasTopConcept instead, so theirs are ignored.
  def self.declares_roots?(submission)
    return false if submission&.hasOntologyLanguage == SKOS

    Array(submission&.hasOntologyRootTerm).any? { |iri| iri.to_s.present? }
  end

  def initialize(ontology, submission, lang:, concept_schemes:, root_set:, path_mode:)
    @ontology = ontology
    @submission = submission
    @lang = lang
    @concept_schemes = concept_schemes
    @root_set = root_set
    @path_mode = path_mode
  end

  # The declared roots when wanted and present, else the structural roots.
  def roots
    @roots ||= declared_roots.presence || structural_roots
  end

  # Top nodes of the tree down to concept. nil or empty when the API has none.
  def tree_to(concept)
    nodes = paths_tree(concept) if @path_mode == PathMode::ALL
    nodes || single_path_tree(concept)
  end

  private

  def structural_roots
    @ontology.explore.roots(concept_schemes: @concept_schemes, lang: @lang)
  end

  # IAO:0000700 roots resolved to classes. [] when the full hierarchy is wanted,
  # the ontology is SKOS (rooted at skos:hasTopConcept) or declares none.
  def declared_roots
    @declared_roots ||= resolve_declared_roots
  end

  def resolve_declared_roots
    return [] if @root_set == RootSet::ALL
    return [] unless self.class.declares_roots?(@submission)

    iris = Array(@submission.hasOntologyRootTerm).map(&:to_s).reject(&:empty?)
    iris.filter_map { |iri| find_class(iri) }
  end

  # The class, or nil when it is not in the ontology.
  def find_class(id)
    found = @ontology.explore.single_class({ include: TREE_INCLUDE, lang: @lang }, id)
    found unless found.nil? || found.errors
  end

  def declared_ids
    @declared_ids ||= declared_roots.map { |root| root.id.to_s }
  end

  def root_ids
    @root_ids ||= array(roots).map { |root| root.id.to_s }
  end

  # The /tree path to concept, re-rooted at the declared roots.
  def single_path_tree(concept)
    nodes = concept.explore.tree(include: TREE_INCLUDE, concept_schemes: @concept_schemes, lang: @lang)
    return nodes if declared_roots.empty? || !nodes.is_a?(Array)

    reroot(nodes)
  end

  # Keep the declared roots found on the tree, with their subtrees, and drop the
  # ancestors above them. The other declared roots follow, collapsed, as in the
  # root view. A tree without any declared root (concept above them all) stays
  # as is, so a selected class is never hidden.
  def reroot(nodes)
    found = declared_in(nodes)
    return nodes if found.empty?

    found + missing_roots(found)
  end

  # Outermost declared roots on the tree. Example: [entity > process > X > Y]
  # with X declared gives [X > Y].
  def declared_in(nodes)
    array(nodes).flat_map do |node|
      declared_ids.include?(node.id.to_s) ? [node] : declared_in(node.children)
    end
  end

  # Declared roots absent from found, as childless copies.
  def missing_roots(found)
    found_ids = found.map { |node| node.id.to_s }
    missing = declared_roots.reject { |root| found_ids.include?(root.id.to_s) }
    missing.map { |root| copy_node(root) }
  end

  # Every root-to-concept path merged into one tree. Nodes off the paths are
  # pruned. nil when no path can be built, so the caller falls back to /tree.
  def paths_tree(concept)
    paths = concept_paths(concept)
    return nil if paths.empty?

    tops = merge_paths(paths.map { |path| trim_to_root(path) })
    mark_leaves(tops)
    tops
  end

  # From paths_to_root, or from parent links when that endpoint fails (some
  # APIs answer 5xx on SKOS).
  def concept_paths(concept)
    return [[concept]] if root_ids.include?(concept.id.to_s)

    endpoint_paths(concept).presence || parent_paths(concept)
  end

  def endpoint_paths(concept)
    self_link = concept.links && concept.links['self']
    return [] if self_link.nil?

    paths = LinkedData::Client::HTTP.get("#{self_link}/paths_to_root", include: TREE_INCLUDE, lang: @lang)
    array(paths).grep(Array)
  rescue StandardError, ApiServerError
    []
  end

  # One path per parent, walking up to a tree root, a parentless class or a
  # class already on the path (cycle).
  def parent_paths(concept, visited = [])
    id = concept.id.to_s
    return [[concept]] if visited.size > MAX_PATH_DEPTH || visited.include?(id) || root_ids.include?(id)

    parents = parents_of(concept)
    return [[concept]] if parents.empty?

    paths = []
    parents.each do |parent|
      parent_paths(parent, visited + [id]).each do |path|
        paths << (path + [concept])
        return paths if paths.size >= MAX_PARENT_PATHS
      end
    end
    paths
  end

  # Memoised by id: a class shared by several paths is fetched once.
  def parents_of(concept)
    @parents ||= {}
    @parents[concept.id.to_s] ||= fetch_parents(concept)
  end

  def fetch_parents(concept)
    array(concept.explore.parents)
  rescue StandardError, ApiServerError
    []
  end

  # Start a path at its last tree root: paths_to_root climbs above the roots
  # the tree shows. Example: roots [B], path [A, B, C] gives [B, C].
  def trim_to_root(path)
    index = path.rindex { |node| root_ids.include?(node.id.to_s) }
    index ? path[index..] : path
  end

  # Each tree node is a copy keyed by its position (the id path from the top):
  # a class sits at several positions, and the parents walk reuses instances,
  # so mutating a source node would corrupt the other positions.
  def merge_paths(paths)
    tops = []
    at_position = {}
    paths.each { |path| merge_path(path, tops, at_position) }
    tops
  end

  # Add one path, reusing the copies of the prefix it shares with earlier ones.
  def merge_path(path, tops, at_position)
    parent = nil
    position = nil
    path.each do |node|
      position = position ? "#{position}/#{node.id}" : node.id.to_s
      parent = at_position[position] ||= attach(copy_node(node), parent, tops)
    end
  end

  # Hang node under parent, or at the top. Reassigns children: the client's
  # Class getter only returns what its writer set.
  def attach(node, parent, tops)
    if parent.nil?
      tops << node
    else
      parent.children = parent.children + [node]
    end
    node
  end

  def copy_node(node)
    copy = node.dup
    copy.children = []
    copy
  end

  # Pruned nodes are leaves: no expand handle.
  def mark_leaves(nodes)
    nodes.each do |node|
      node.hasChildren = node.children.any?
      mark_leaves(node.children)
    end
  end

  # API answers are an Array, or an error object.
  def array(value)
    value.is_a?(Array) ? value : []
  end
end
