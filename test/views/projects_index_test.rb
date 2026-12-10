# frozen_string_literal: true

require 'test_helper'

# The projects list
class ProjectsIndexTest < ActionView::TestCase
  PROJECT = OpenStruct.new(acronym: 'PRJ', name: 'A project', homePage: 'http://example.org', ontologyUsed: [],
                           creator: ['http://data.example.org/users/alice'])
  DELETE_FORM = "form[action='/projects/PRJ'][data-turbo=true]"

  test 'admins confirm the deletion of a project' do
    @projects = [PROJECT]
    session[:user] = OpenStruct.new(id: 'http://data.example.org/users/admin', admin?: true)

    render template: 'projects/index'

    assert_select "#{DELETE_FORM}[data-turbo-confirm='Are you sure?'] input[name=_method][value=delete]"
  end
end
