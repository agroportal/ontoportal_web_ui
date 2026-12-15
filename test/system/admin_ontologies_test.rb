# frozen_string_literal: true

require 'application_system_test_case'
require 'minitest/mock'

# The admin console's ontologies table, drawn by bp_admin.js from the
# ontologies report. The report is faked: one ontology with a problem, one
# without, so the All / Problem Only toggle has something to filter.
class AdminOntologiesTest < ApplicationSystemTestCase
  REPORT_URL = AdminHelper::ONTOLOGIES_URL
  REPORT_DATE = '12/09/2026, 10:00 AM'

  REPORT = {
    report_date_generated: REPORT_DATE,
    ontologies: {
      BROKEN: {
        problem: true, format: 'OWL', administeredBy: ['admin'], logFilePath: '',
        date_created: REPORT_DATE, report_date_updated: REPORT_DATE,
        errErrorStatus: ['ERROR_RDF'], errMissingStatus: []
      },
      HEALTHY: {
        problem: false, format: 'SKOS', administeredBy: ['admin'], logFilePath: '',
        date_created: REPORT_DATE, report_date_updated: REPORT_DATE,
        errErrorStatus: [], errMissingStatus: []
      }
    }
  }.to_json

  setup do
    WebMock.disable!
    @logged_user = fixtures(:users)[:jane]
    login_in_as(@logged_user, admin: true)
  end

  teardown do
    delete_user(@logged_user)
  end

  test 'the table opens on the ontologies with a problem' do
    with_fake_report do
      visit '/admin?section=ontology-administration'

      within '#adminOntologies tbody' do
        assert_selector 'tr', text: 'BROKEN'
        assert_no_selector 'tr', text: 'HEALTHY'
      end
    end
  end

  test 'all lists every ontology' do
    with_fake_report do
      visit '/admin?section=ontology-administration'
      find('#show_all_ontologies_action').click

      within '#adminOntologies tbody' do
        assert_selector 'tr', text: 'BROKEN'
        assert_selector 'tr', text: 'HEALTHY'
      end
    end
  end

  private

  # Every other API call still reaches the API.
  def with_fake_report(&block)
    get = LinkedData::Client::HTTP.method(:get)
    fake_get = ->(path, params = {}, options = {}) { path == REPORT_URL ? REPORT : get.call(path, params, options) }

    LinkedData::Client::HTTP.stub(:get, fake_get, &block)
  end
end
