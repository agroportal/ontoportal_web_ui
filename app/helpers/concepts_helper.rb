# frozen_string_literal: true
module ConceptsHelper
  include TermsReuses, UrlsHelper

  # conceptid asking the tree for its top level
  TREE_ROOT_ID = 'root'

  def concept_path(id, ontology_id, language)
    "/ontologies/#{ontology_id}?p=classes&conceptid=#{escape(id)}&language=#{language}"
  end

  def concept_link(acronym, child, language)
    child.id.eql?('bp_fake_root') ? '#' : "/ontologies/#{acronym}/concepts/show?id=#{CGI.escape(child.id)}&language=#{language}"
  end

  def concept_children_link(acronym, child, language, concept_schemes)
    "/ontologies/#{acronym}/concepts?conceptid=#{CGI.escape(child.id)}&concept_schemes=#{concept_schemes.join(',')}&language=#{language}"
  end

  def concept_tree_data(acronym, child, language, concept_schemes)
    href = concept_link(acronym, child, language)
    children_link = concept_children_link(acronym, child, language, concept_schemes)
    data = {
      conceptid: child.id,
      'active-collections-value': child.isInActiveCollection || [],
      'collections-value': child.memberOf || [],
      'skos-collection-colors-target': 'collection',
    }
    [children_link, data, href]
  end

  def concepts_tree_component(root, selected_concept, acronym, concept_schemes, language, sub_tree: false, id: nil,
                              auto_click: false, submission: @submission)
    tree_component(root, selected_concept, target_frame: 'concept_show', sub_tree: sub_tree, id: id,
                                           auto_click: auto_click, submission: submission) do |child|
      concept_tree_data(acronym, child, language, concept_schemes)
    end
  end

  # Tree mode params the tree frame carries, so the modes survive reloads and
  # shared links. Example: "&tree_mode=paths&tree_roots=full".
  def tree_mode_query
    path_mode = ClassTreeService::PathMode.parse(params[:tree_mode])
    root_set = ClassTreeService::RootSet.parse(params[:tree_roots])

    query = ''
    query += "&tree_mode=#{path_mode}" if path_mode == ClassTreeService::PathMode::ALL
    query += "&tree_roots=#{root_set}" if root_set == ClassTreeService::RootSet::ALL
    query
  end

  # Concept the tree frame opens on. With no class requested, an ontology with
  # declared roots opens on its root list rather than drilling into the first.
  def tree_start_id(concept, submission)
    return concept.id if concept_id_param_exist?(params)
    return concept.id if ClassTreeService::RootSet.parse(params[:tree_roots]) == ClassTreeService::RootSet::ALL
    return concept.id unless ClassTreeService.declares_roots?(submission)

    TREE_ROOT_ID
  end

  def exclude_relation?(relation_to_check, ontology = nil)
    excluded_relations = %w[type rdf:type [R] SuperClass InstanceCount]

    # Show or hide property based on the property and ontology settings
    if ontology
      # TODO_REV: Handle obsolete classes
      # Hide owl:deprecated if a user has set class or property based obsolete checking
      # if !ontology.obsoleteParent.nil? && relation_to_check.include?("owl:deprecated") ||
      #    !ontology.obsoleteProperty.nil? && relation_to_check.include?("owl:deprecated")
      #   return true
      # end
    end
    excluded_relations.each do |relation|
      return true if relation_to_check.include?(relation)
    end
    false
  end

  def get_concept_id(params, concept, root)
    return nil if concept.nil?

    if concept_id_param_exist?(params)
      concept.nil? ? '' : concept.id
    elsif root && !root.children.first.nil?
      root.children.first.id
    end
  end

  def sub_menu_active?(section)
    params["sub_menu"]&.eql? section
  end

  def sub_menu_active_class(section)
    "active show" if sub_menu_active?(section)
  end

  def default_sub_menu?
    !sub_menu_active?('list') && !sub_menu_active?('date')
  end

  def default_sub_menu_class
    "active show" if default_sub_menu?
  end

  ENTITY_GRAPH_FEATURE = 'ENTITY_GRAPH'.freeze
  # `view` param value that opens a class page on its Graph tab
  ENTITY_GRAPH_VIEW = 'concept-graph'.freeze

  def entity_graph_enabled?
    user = session[:user] rescue nil
    Flipper.enabled?(ENTITY_GRAPH_FEATURE, user)
  end

  # Double-clicking a graph node reloads the page on the clicked class; keep
  # the user on the Graph tab instead of falling back to Details
  def entity_graph_view?
    entity_graph_enabled? && params[:view].eql?(ENTITY_GRAPH_VIEW)
  end

  # Page of a class, opened on its Graph tab; the graph appends `conceptid`
  def entity_graph_class_url(ontology_acronym, language)
    "/ontologies/#{ontology_acronym}?p=classes&view=#{ENTITY_GRAPH_VIEW}&language=#{language}"
  end

  # UI strings of the concept-graph Stimulus controller. I18n.t, not t: t
  # can't return a subtree once $RESOURCE_TERM is set, and "upper ontology"
  # must stay as is
  def entity_graph_i18n
    I18n.t('concepts.entity_graph.ui')
  end

  def concept_label(ont_id, cls_id)
    @ontology = LinkedData::Client::Models::Ontology.find(ont_id)
    @ontology ||= LinkedData::Client::Models::Ontology.find_by_acronym(ont_id).first
    ontology_not_found(ont_id) if @ontology.nil? || @ontology.errors
    cls = @ontology.explore.single_class({language: request_lang, include: 'prefLabel'}, cls_id)
    cls&.prefLabel || cls_id
  end

  def concept_id_param_exist?(params)
    !(params[:conceptid].nil? || params[:conceptid].empty? || params[:conceptid].eql?("root") ||
      params[:conceptid].eql?("bp_fake_root"))
  end

  def concept_date(concept)
    date = concept.modified || concept.created
    Date.parse(date) if date
  end

  def sorted_by_date_url(page = 1, last_concept = nil)
    out = "/ajax/classes/date_sorted_list?ontology=#{@ontology.acronym}&page=#{page}&language=#{request_lang}"
    out += "&last_date=#{concept_date(last_concept)}" if last_concept
    out
  end

  def same_period?(year, month, date)
    return false if date.nil?
    date = Date.parse(date.to_s)
    year.eql?(date.year) && month.eql?(date.strftime('%B'))
  end

  def concepts_li_list(concepts, auto_click: false, selected_id: nil, submission: nil)
    out = ''
    concepts.each do |concept|
      children_link, data, href = concept_tree_data(@ontology.acronym, concept, request_lang, [])

      out += render TreeLinkComponent.new(child: concept, href: href,
                                          children_href: '#', selected: concept.id.eql?(selected_id) && auto_click,
                                          target_frame: 'concept_show', data: data, is_reused: concept_reused?(submission: submission, concept_id: concept.id))
    end
    out
  end

  def render_concepts_by_dates(auto_click: false, submission: @submission)
    return if @concepts_year_month.empty?

    first_year, first_month_concepts = @concepts_year_month.shift
    first_month, first_concepts = first_month_concepts.shift
    out = ''
    if same_period?(first_year, first_month, @last_date)
      out += "<ul>#{concepts_li_list(first_concepts, auto_click: auto_click, submission: submission)}</ul>"
    else
      tmp = {}
      tmp[first_month] = first_concepts
      first_month_concepts = tmp.merge(first_month_concepts)
    end
    tmp = {}
    tmp[first_year] = first_month_concepts
    @concepts_year_month = tmp.merge(@concepts_year_month)
    selected_id = @concepts.first.id if @page.page.eql?(1)
    @concepts_year_month.each do |year, month_concepts|
      month_concepts.each do |month, concepts|
        out += "<ul> #{month + ' ' + year.to_s}"
        out += concepts_li_list(concepts, auto_click: auto_click, selected_id: selected_id,
                                          submission: submission)
        out += '</ul>'
      end
    end
    raw out
  end

  def concept_list_url(page = 1, collection_id, acronym, concept_id: nil)
    out = "/ajax/classes/list?ontology_id=#{acronym}&collectionid=#{collection_id}&page=#{page}&language=#{request_lang}"
    out += "&conceptid=#{escape(concept_id)}" if concept_id
    out
  end


  def add_synonym_button
    return unless change_requests_enabled?(@ontology.acronym)

    if session[:user].nil?
      link_to(login_index_path(redirect: concept_redirect_path),
              role: 'button',
              class: 'btn btn-link',
              aria: { label: 'Create synonym' }) do
        content_tag(:i, '', class: 'fas fa-plus-circle fa-lg', aria: { hidden: 'true' }).html_safe
      end
    else
      link_to_modal(nil, change_requests_create_synonym_path(concept_id: @concept.id, concept_label: @concept.prefLabel,
                                                             ont_acronym: @ontology.acronym),
                    role: 'button',
                    class: 'btn btn-link',
                    aria: { label: 'Create synonym' },
                    data: { show_modal_title_value: "Add synonym proposal for #{@concept.prefLabel}" }) do
        content_tag(:i, '', class: 'fas fa-plus-circle fa-lg', aria: { hidden: 'true' }).html_safe
      end
    end
  end

  def remove_synonym_button
    return unless change_requests_enabled?(@ontology.acronym)

    if session[:user].nil?
      link_to(login_index_path(redirect: concept_redirect_path),
              role: 'button',
              class: 'btn btn-link',
              aria: { label: 'Remove a synonym' }) do
        content_tag(:i, '', class: 'fas fa-minus-circle fa-lg', aria: { hidden: 'true' }).html_safe
      end
    else
      link_to('#', role: 'button', class: 'btn btn-link', aria: { label: 'Remove a synonym' }) do
        content_tag(:i, '', class: 'fas fa-minus-circle fa-lg', aria: { hidden: 'true' }).html_safe
      end
    end
  end

  def synonym_qualifier_select(form)
    options = [%w[exact exact], %w[narrow narrow], %w[broad broad], %w[related related]]
    form.select :qualifier, options_for_select(options, 0), {}, { class: 'form-select' }
  end

  private

  def concept_redirect_path
    ontology_path(@ontology.acronym, p: 'classes', conceptid: @concept.id)
  end
end
