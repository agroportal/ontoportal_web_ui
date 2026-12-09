# frozen_string_literal: true

require 'test_helper'
require 'minitest/mock'

class Admin::GroupsControllerTest < ActionController::TestCase
  ADMIN = OpenStruct.new('admin?' => true, flipper_id: 'User;admin')

  test 'tells an empty groups list apart from agents' do
    LinkedData::Client::HTTP.stub(:get, []) do
      get :index, session: { user: ADMIN }
    end

    assert_response :success
    assert_select 'tr.empty-state', text: I18n.t('admin.groups.index.no_groups')
  end
end
