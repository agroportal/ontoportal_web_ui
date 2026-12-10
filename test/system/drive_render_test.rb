# frozen_string_literal: true

require 'application_system_test_case'

# A Turbo Drive render (Turbo.visit, a data-turbo form answered with a
# redirect) swaps <body>, where the layouts load the Sprockets application.js
class DriveRenderTest < ApplicationSystemTestCase
  PROJECTS_PATH = '/projects'

  # Marks the old body: gone once Drive renders the next page
  STALE_BODY_ID = 'stale-body'

  # Body scripts Drive re-runs load async: give them time to bind
  SCRIPT_RUN_WAIT_MS = 1000

  test 'a Drive render keeps one set of document handlers' do
    visit PROJECTS_PATH
    handlers_before = document_handlers

    drive_visit PROJECTS_PATH

    assert_equal handlers_before, document_handlers
  end

  test 'popup links still open a popup after a Drive render' do
    visit PROJECTS_PATH
    drive_visit PROJECTS_PATH
    stub_window_open

    click_by_script 'submitFeedbackMenuItem'
    click_by_script 'projects-help'

    opened = page.evaluate_script('window.openedUrls')
    assert_equal 2, opened.size
    assert(opened.all? { |url| url.include?('pop=true') })
  end

  private

  # Event type => number of jQuery handlers on document, e.g. { "click" => 6 }
  def document_handlers
    page.evaluate_async_script(<<~JS, SCRIPT_RUN_WAIT_MS)
      const [waitMs, done] = arguments
      setTimeout(() => {
        const events = jQuery._data(document, 'events') || {}
        done(Object.fromEntries(Object.entries(events).map(([type, handlers]) => [type, handlers.length])))
      }, waitMs)
    JS
  end

  def drive_visit(path)
    page.execute_script("document.body.insertAdjacentHTML('beforeend', '<div id=\"#{STALE_BODY_ID}\"></div>')")
    page.execute_script('Turbo.visit(arguments[0])', path)

    assert_no_selector "##{STALE_BODY_ID}", visible: :all
  end

  # Records window.open calls instead of opening windows
  def stub_window_open
    page.execute_script(<<~JS)
      window.openedUrls = []
      window.open = (url) => {
        window.openedUrls.push(url)
        return { focus() {} }
      }
    JS
  end

  # The links sit in closed dropdowns: click them from the page
  def click_by_script(id)
    page.execute_script('document.getElementById(arguments[0]).click()', id)
  end
end
