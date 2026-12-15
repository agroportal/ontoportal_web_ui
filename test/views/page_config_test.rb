# frozen_string_literal: true

require 'test_helper'

class PageConfigTest < ActionView::TestCase
  test 'keeps a value from closing the script tag' do
    data = { 'config' => { 'ui_url' => '</script><script>alert(1)</script>' } }

    render partial: 'layouts/page_config', locals: { data: data }

    assert_equal 1, rendered.scan('</script>').size
    assert_equal data, JSON.parse(Nokogiri::HTML5.fragment(rendered).at('script#page-config').text)
  end
end
