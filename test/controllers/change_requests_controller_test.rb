# frozen_string_literal: true

require 'test_helper'
require 'minitest/mock'

# Synonym proposals open in the application modal, which also shows their
# outcome. change_request.yml enables them for STY in tests.
class ChangeRequestsControllerTest < ActionDispatch::IntegrationTest
  ACRONYM = 'STY'
  CONCEPT = { concept_id: 'http://purl.bioontology.org/ontology/STY/T071', concept_label: 'Entity' }.freeze
  MODAL_FRAME = 'application_modal_content'
  # Seeded by bin/run_api
  PORTAL_ADMIN = { username: 'admin', password: 'password' }.freeze
  # What IssueCreatorService returns: the GitHub client it needs is disabled
  ISSUE = { 'id' => 'I_1', 'url' => 'https://github.com/example/repo/issues/1' }.freeze

  setup do
    post login_index_url, params: { user: PORTAL_ADMIN }
  end

  test 'the synonym form opens in the application modal' do
    get change_requests_create_synonym_path(**CONCEPT, ont_acronym: ACRONYM), headers: { 'Turbo-Frame' => MODAL_FRAME }

    assert_response :success
    assert_select "turbo-frame##{MODAL_FRAME} form[action='#{change_requests_path}']"
  end

  test 'a synonym proposal shows its issue in the modal' do
    synonym = { preferred_label: 'Thing', qualifier: 'exact', comment: '' }
    proposal = { **CONCEPT, ont_acronym: ACRONYM, operation: KGCL::Operations::NEW_SYNONYM, create_synonym: synonym }

    IssueCreatorService.stub(:call, ISSUE) do
      post change_requests_path, params: proposal, as: :turbo_stream
    end

    assert_response :success
    assert_turbo_stream action: :update, target: MODAL_FRAME do
      assert_select "a[href='#{ISSUE['url']}']"
    end
  end
end
