# frozen_string_literal: true

module JsonLdHelper
  JSON_LD = 'application/ld+json'

  # <script type="application/ld+json"> for the page head; nothing without data.
  # json_escape keeps a "</script>" inside a value from closing the tag.
  def json_ld_tag(data)
    return if data.blank?

    tag.script(ERB::Util.json_escape(data.to_json).html_safe, type: JSON_LD)
  end
end
