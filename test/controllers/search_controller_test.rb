# frozen_string_literal: true

require 'test_helper'

class SearchControllerTest < ActionController::TestCase
  test 'jump to searches the labels of every language' do
    get :json_search, params: { id: 'STY', q: 'Organism', objecttypes: 'class', lang: 'all' }

    assert_response :success
    assert_match(/\AOrganism\|/, response.body)
  end
end
