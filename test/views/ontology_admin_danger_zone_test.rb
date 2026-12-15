# frozen_string_literal: true

require 'test_helper'

# The Danger Zone of the ontology admin page
class OntologyAdminDangerZoneTest < ActionView::TestCase
  VISIBILITY_FORM = "form[action='/ontologies/STY/administration/visibility']"
  # As the API lists them: user URIs
  USERS = %w[http://data.example.org/users/alice http://data.example.org/users/bob].freeze

  test 'offers to make a public ontology private' do
    @ontology = OpenStruct.new(acronym: 'STY', viewingRestriction: 'public')

    render partial: 'ontologies/admin/danger_zone'

    assert_select '.danger-zone-item p', text: 'This ontology is currently public.'
    assert_select "#{VISIBILITY_FORM} input[name=visibility][value=private]"
    assert_select "#{VISIBILITY_FORM}[data-turbo=true][data-turbo-confirm] button", text: 'Change to private'
  end

  test 'offers to make a private ontology public' do
    @ontology = OpenStruct.new(acronym: 'STY', viewingRestriction: 'private')

    render partial: 'ontologies/admin/danger_zone'

    assert_select "#{VISIBILITY_FORM} input[name=visibility][value=public]"
    assert_select "#{VISIBILITY_FORM} button", text: 'Change to public'
  end

  # Administrators grant access now: the menu only switches the visibility
  test 'lists the accounts allowed to see a private ontology' do
    @ontology = OpenStruct.new(acronym: 'STY', viewingRestriction: 'private')
    @acl = USERS

    render partial: 'ontologies/admin/danger_zone'

    assert_select '.danger-zone-item p', text: 'Accounts allowed: alice and bob.'
    assert_select '.dropdown-menu .dropdown-item', count: 1
  end

  test 'says when no account is allowed besides the administrators' do
    @ontology = OpenStruct.new(acronym: 'STY', viewingRestriction: 'private')
    @acl = []

    render partial: 'ontologies/admin/danger_zone'

    assert_select '.danger-zone-item p', text: 'No account is allowed besides its administrators.'
  end

  test 'manages the administrators' do
    @ontology = OpenStruct.new(acronym: 'STY', viewingRestriction: 'public', administeredBy: USERS)

    render partial: 'ontologies/admin/danger_zone'

    assert_select '.danger-zone-item p', text: 'Administrators can see and modify metadata, even if the ontology is private.'
    # The modal lists them
    assert_not_includes rendered, 'alice'
    assert_select "a.btn-outline-danger[href='/ontologies/STY/administration/administrators']", text: 'Manage administrators'
  end

  test 'sends the deletion to support' do
    @ontology = OpenStruct.new(acronym: 'STY', viewingRestriction: 'public')

    render partial: 'ontologies/admin/danger_zone'

    assert_select '.danger-zone-item:last-child' do
      assert_select 'p', text: 'Deleting an ontology is restricted to portal administrators. Please contact support.'
      assert_select 'a, button', count: 0
    end
  end
end
