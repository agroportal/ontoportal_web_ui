# frozen_string_literal: true

require 'test_helper'

# Search engines read the schema.org description from the page head
class SchemaOrgPagesTest < ActionDispatch::IntegrationTest
  test 'the home page describes the portal' do
    get root_path

    assert_response :success
    assert_equal 'DataCatalog', json_ld['@type']
  end

  test 'the ontology summary describes the ontology' do
    get '/ontologies/STY', headers: { 'Accept' => 'text/html' }

    assert_response :success
    assert_equal ['Dataset', ['STY']], json_ld.values_at('@type', 'identifier')
  end

  private

  def json_ld
    script = css_select('head script[type="application/ld+json"]').first
    assert script, 'No JSON-LD in the page head'

    JSON.parse(script.text)
  end
end
