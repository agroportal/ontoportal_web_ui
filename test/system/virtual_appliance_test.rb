# frozen_string_literal: true

require 'application_system_test_case'

# Admins list the accounts allowed to download the appliance
class VirtualApplianceTest < ApplicationSystemTestCase
  ACCOUNT_ID = 'appliance-tester'
  EXPORT = '#export'
  CSV_DATA_URI = 'data:application/csv;charset=utf-8,'

  setup do
    WebMock.disable!
    VirtualApplianceUser.create!(user_id: ACCOUNT_ID)
  end

  teardown do
    VirtualApplianceUser.where(user_id: ACCOUNT_ID).delete_all
  end

  test 'the export link carries the accounts as CSV' do
    login_in_as(fixtures(:users)[:john], admin: true)
    visit virtual_appliance_index_path
    find(EXPORT).click

    href = find(EXPORT)[:href]
    assert href.start_with?(CSV_DATA_URI)
    assert_includes CGI.unescape(href.delete_prefix(CSV_DATA_URI)), %("#{ACCOUNT_ID}")
  end
end
