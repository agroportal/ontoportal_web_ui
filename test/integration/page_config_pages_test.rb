# frozen_string_literal: true

require 'test_helper'
require 'minitest/mock'

# Layouts give page scripts their data as JSON (layouts/_page_config)
class PageConfigPagesTest < ActionDispatch::IntegrationTest
  APPLIANCE = ActiveSupport::EnvironmentInquirer.new('appliance')

  test 'the ontology summary gives its ontology' do
    get '/ontologies/STY', headers: { 'Accept' => 'text/html' }

    assert_response :success
    assert_equal 'STY', page_config.dig('ontology', 'acronym')
    assert_equal $UI_URL, page_config.dig('config', 'ui_url')
  end

  test 'a tool page gives an empty config' do
    get '/tools'

    assert_response :success
    assert_equal({ 'config' => { 'ui_url' => '' }, 'user' => {}, 'ont_chart' => {} }, page_config)
  end

  # Prod and stage render layouts/appliance, which dev and tests never do
  test 'the appliance layout gives the config' do
    Rails.stub(:env, APPLIANCE) { get root_path }

    assert_response :success
    assert_equal $UI_URL, page_config.dig('config', 'ui_url')
  end

  private

  def page_config
    script = css_select('body script#page-config[type="application/json"]').first
    assert script, 'No page config in the page body'

    JSON.parse(script.text)
  end
end
