# frozen_string_literal: true

require 'application_system_test_case'

# Site-wide and home page notices: [close] hides them and a cookie keeps
# them closed on the next visits
class NoticesTest < ApplicationSystemTestCase
  NOTICE = '#notice_message'
  MESSAGE = 'Scheduled maintenance'

  setup do
    WebMock.disable!
    @site_notice = $SITE_NOTICE
    @front_notice = $FRONT_NOTICE
  end

  teardown do
    $SITE_NOTICE = @site_notice
    $FRONT_NOTICE = @front_notice
  end

  test 'a closed site notice stays closed' do
    $SITE_NOTICE = { maintenance_notice: MESSAGE }

    assert_notice_closes('/ontologies/STY')
  end

  test 'a closed home page notice stays closed' do
    $FRONT_NOTICE = MESSAGE

    assert_notice_closes(root_path)
  end

  private

  def assert_notice_closes(path)
    visit path
    find(NOTICE, text: MESSAGE).click_link('[close]')
    assert_no_selector NOTICE

    visit path
    assert_no_text MESSAGE
  end
end
