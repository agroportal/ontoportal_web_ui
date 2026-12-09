# frozen_string_literal: true

require 'test_helper'

class ThemeHelperTest < ActionView::TestCase
  setup do
    @original_theme = $UI_THEME
  end

  teardown do
    $UI_THEME = @original_theme
  end

  # Logical asset names, e.g. /assets/themes/agroportal-<digest>.css => themes/agroportal
  def linked_stylesheets
    Nokogiri::HTML.fragment(view.stylesheet_tags).css('link').map do |link|
      link['href'].delete_prefix('/assets/').sub(/(\.debug)?-\h+\.css\z/, '')
    end
  end

  test 'links the theme stylesheet last, so it overrides the others' do
    $UI_THEME = 'AgroPortal'

    assert_equal 'agroportal', view.ui_theme
    assert_equal %w[jquery-ui flag-icon application themes/agroportal], linked_stylesheets
  end

  test 'links no theme stylesheet for a theme without one' do
    $UI_THEME = :testportal

    assert_equal %w[jquery-ui flag-icon application], linked_stylesheets
  end
end
