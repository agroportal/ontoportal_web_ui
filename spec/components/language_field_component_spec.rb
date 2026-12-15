# frozen_string_literal: true

require "rails_helper"

RSpec.describe LanguageFieldComponent, type: :component do
  it "renders the language's country flag with flag-icons classes" do
    result = render_inline(described_class.new(value: "http://lexvo.org/id/iso639-3/fra"))

    expect(result.css("span.fi.fi-fr")).to be_present
  end

  # Languages map to a country: English shows the British flag
  it "maps the language to its country" do
    result = render_inline(described_class.new(value: "en"))

    expect(result.css("span.fi.fi-gb")).to be_present
  end

  it "uses the flag the caller forces" do
    result = render_inline(described_class.new(value: "pt", flag: "br"))

    expect(result.css("span.fi.fi-br")).to be_present
  end
end
