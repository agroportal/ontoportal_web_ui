# frozen_string_literal: true

require 'test_helper'
require 'minitest/mock'

class InstancesHelperTest < ActionView::TestCase
  include InstancesHelper

  CLASS_ID = 'http://www.w3.org/2002/07/owl#DatatypeProperty'

  def link_text(label)
    stub(:concept_label, label) do
      Nokogiri::HTML.fragment(link_to_class('OESO-CORE', CLASS_ID)).text
    end
  end

  # language=all: the API client returns prefLabel as a language map
  test 'a class link shows the label of a language map' do
    label = OpenStruct.new(links: nil, context: nil, '@none': 'DatatypeProperty')

    assert_equal 'DatatypeProperty', link_text(label)
  end

  test 'a class link shows a plain label as is' do
    assert_equal 'DatatypeProperty', link_text('DatatypeProperty')
  end
end
