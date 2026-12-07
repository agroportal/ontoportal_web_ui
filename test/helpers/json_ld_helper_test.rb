# frozen_string_literal: true

require 'test_helper'

class JsonLdHelperTest < ActionView::TestCase
  test 'keeps a value from closing the script tag' do
    data = { 'description' => '</script><script>alert(1)</script>' }

    html = json_ld_tag(data)

    assert_equal 1, html.scan('</script>').size
    assert_equal data, JSON.parse(Nokogiri::HTML5.fragment(html).at('script').text)
  end
end
