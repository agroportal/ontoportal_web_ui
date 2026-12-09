# frozen_string_literal: true

require 'test_helper'

class NotesTableTest < ActionView::TestCase
  # Any of these makes table_component_controller.js start DataTables
  DATATABLE_VALUES = %w[sortcolumn searching paging server-side].freeze

  setup do
    @ontology = OpenStruct.new(acronym: 'STY')
  end

  # DataTables 1.13 throws on the colspan "no notes" row
  test 'skips DataTables on an empty notes list' do
    @notes = []

    render partial: 'notes/notes', locals: { parent_id: 'STY', parent_type: 'ontology' }

    assert_select 'td', text: I18n.t('notes.no_notes')
    DATATABLE_VALUES.each do |value|
      assert_select "[data-table-component-#{value}-value]", count: 0
    end
  end
end
