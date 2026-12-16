# frozen_string_literal: true

require 'test_helper'
require 'minitest/mock'

class HostingOntologyServiceTest < ActiveSupport::TestCase
  AGROVOC_URI = 'http://aims.fao.org/aos/agrovoc/c_3592'
  OBO_URI = 'http://purl.obolibrary.org/obo/GO_0042750'

  setup do
    Rails.cache.clear
    @rest = LinkedData::Client.settings.rest_url.chomp('/')
  end

  # ASFA and AGROTERMOS reuse AGROVOC's URIs, and prod ranks ASFA first
  test 'the ontology named by the URI namespace wins' do
    assert_equal 'AGROVOC', host_of(AGROVOC_URI, %w[ASFA AGROVOC AGROTERMOS])
  end

  test 'otherwise the first hit wins' do
    assert_equal 'GO', host_of(OBO_URI, %w[GO PO])
  end

  test 'a URI hosted nowhere has no host' do
    assert_nil host_of(AGROVOC_URI, [])
  end

  test 'hits on another URI are ignored' do
    other = OpenStruct.new(id: "#{AGROVOC_URI}0", links: { 'ontology' => "#{@rest}/ontologies/AGROVOC" })

    host = LinkedData::Client::Models::Class.stub(:search, OpenStruct.new(collection: [other], errors: [])) do
      HostingOntologyService.call(AGROVOC_URI)
    end

    assert_nil host
  end

  test 'a URI that is not a link is not searched' do
    unexpected = ->(*) { flunk 'Only http(s) URIs can be hosted' }

    LinkedData::Client::Models::Class.stub(:search, unexpected) do
      assert_nil HostingOntologyService.call('skos:Concept')
    end
  end

  # A failed search must not hide the host for a whole cache lifetime
  test 'a failed search is asked again' do
    failed = OpenStruct.new(collection: [], errors: ['Problem retrieving'])

    LinkedData::Client::Models::Class.stub(:search, failed) do
      assert_nil HostingOntologyService.call(AGROVOC_URI)
    end

    assert_equal 'AGROVOC', host_of(AGROVOC_URI, %w[AGROVOC])
  end

  private

  def host_of(uri, acronyms)
    hits = acronyms.map do |acronym|
      OpenStruct.new(id: uri, links: { 'ontology' => "#{@rest}/ontologies/#{acronym}" })
    end

    LinkedData::Client::Models::Class.stub(:search, OpenStruct.new(collection: hits, errors: [])) do
      HostingOntologyService.call(uri)
    end
  end
end
