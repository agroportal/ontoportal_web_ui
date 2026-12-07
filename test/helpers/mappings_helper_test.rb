# frozen_string_literal: true

require 'test_helper'
require 'minitest/mock'

class MappingsHelperTest < ActionView::TestCase
  include MappingsHelper
  include ApplicationHelper
  include ComponentsHelper
  include UrlsHelper

  AGROVOC_URI = 'http://aims.fao.org/aos/agrovoc/c_3592'
  THESAGRO_URI = 'http://sistemas.agricultura.gov.br/tematres/vocab/thesagro/1134'

  setup do
    Rails.cache.clear
    @rest = LinkedData::Client.settings.rest_url.chomp('/')
    @concept = OpenStruct.new(id: THESAGRO_URI, links: api_links('THESAGRO', THESAGRO_URI))
  end

  # A SKOS mapping read from THESAGRO's content: the API returns its target as
  # an external class, even though AGROVOC hosts it (issue #1367)
  test 'a SKOS target hosted here links to its ontology' do
    hits = %w[ASFA AGROVOC AGROTERMOS].map { |acronym| hit(acronym) }

    cls_link, ont_link, = LinkedData::Client::Models::Class.stub(:search, search_page(hits)) do
      mapping_links(skos_mapping, @concept)
    end

    assert_includes ont_link, 'href="/ontologies/AGROVOC"'
    assert_includes ont_link, '>AGROVOC</a>'
    assert_includes cls_link, "ontology=AGROVOC&amp;id=#{CGI.escape(AGROVOC_URI)}"
  end

  test 'a SKOS target hosted nowhere stays external' do
    cls_link, ont_link, = LinkedData::Client::Models::Class.stub(:search, search_page([])) do
      mapping_links(skos_mapping, @concept)
    end

    assert_includes ont_link, 'href="http://aims.fao.org/aos/agrovoc"'
    assert_includes cls_link, "href='#{AGROVOC_URI}'"
  end

  private

  # What the API returns for skos:exactMatch: the target's "ontology" is its
  # URI minus the last segment
  def skos_mapping
    target = OpenStruct.new(id: AGROVOC_URI,
                            links: { 'self' => AGROVOC_URI, 'ontology' => 'http://aims.fao.org/aos/agrovoc' })

    OpenStruct.new(classes: [@concept, target], source: 'SKOS:EXACT_MATCH', process: nil)
  end

  def api_links(acronym, uri)
    { 'self' => "#{@rest}/ontologies/#{acronym}/classes/#{CGI.escape(uri)}",
      'ontology' => "#{@rest}/ontologies/#{acronym}" }
  end

  def hit(acronym)
    OpenStruct.new(id: AGROVOC_URI, links: api_links(acronym, AGROVOC_URI))
  end

  def search_page(hits)
    OpenStruct.new(collection: hits, errors: [])
  end
end
