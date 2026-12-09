module MultiLanguagesHelper
  include OntologiesHelper, ComponentsHelper
  def portal_lang
    session[:locale] || 'en'
  end

  # Language used to fetch the content of the browsed ontology.
  #
  # The requested language (the +language+/+lang+ param, the portal language
  # otherwise) is only kept when the submission declares it: the API answers
  # with the concept URI fragment instead of a label when an ontology has no
  # translation in the asked language, which shows up as digits in the trees of
  # ontologies like THESAGRO, only available in Brazilian Portuguese. In that
  # case fall back to the first language the ontology actually provides.
  def request_lang(*submissions)
    requested_lang = (params[:language] || params[:lang] || portal_lang).to_s.upcase

    return requested_lang if requested_lang.eql?('ALL')

    available_langs = available_content_languages(*submissions)

    return requested_lang if available_langs.empty? || available_langs.include?(requested_lang)

    # 'EN' is served by a submission translated in 'EN-US'
    requested_base_lang = requested_lang.split('-').first
    available_langs.find { |lang| lang.split('-').first.eql?(requested_base_lang) } || available_langs.first
  end

  # Languages the browsed ontology is available in, upcased. +naturalLanguage+
  # is not part of the API default attribute set, so gather it from every
  # submission the request has at hand.
  def available_content_languages(*submissions)
    submissions = submissions.compact
    submissions = [@submission, @submission_latest].compact if submissions.empty?
    submissions.flat_map { |submission| submission_languages(submission) }.map(&:upcase).uniq
  end

  def portal_language_help_text
    t('language.portal_language_help_text')
  end

  def portal_languages
    {
      en: { badge: nil, disabled: false },
      fr: { badge: nil, disabled: false },
      # Brazilian Portuguese wording; beta until Embrapa reviews the translation
      pt: { badge: 'beta', disabled: false, flag: 'br' },
      it: { badge: 'coming', disabled: true },
      de: { badge: 'coming', disabled: true }
    }
  end

  def portal_language_enabled?(lang)
    portal_languages.reject { |_k, x| x[:disabled] }.keys.include?(lang)
  end

  def portal_language_selector
    languages = portal_languages
    selected_language = portal_lang
    selected_language = content_tag(:span, selected_language.upcase, data: { controller: 'tooltip' }, title: portal_language_help_text)
    render DropdownButtonComponent.new do |d|
      d.with_header { selected_language }
      d.with_section(divide: false, selected_index: languages.find_index(selected_language)) do |s|
        languages.each do |lang, metadata|
          s.with_item do
            text = content_tag(:div, class: 'd-flex align-items-center') do
              content_tag(:span, render(LanguageFieldComponent.new(value: lang, auto_label: true, flag: metadata[:flag])), class: 'me-1') + beta_badge(metadata[:badge])
            end
            link_options = { data: { turbo: false } }

            if metadata[:disabled]
              link_options[:class] = 'disabled-link'
              link_options[:disabled] = 'disabled'
            end

            link_to(text, "/locale/#{lang}", link_options)
          end
        end

      end
    end
  end

  def search_language_help_text
    content_tag(:div, style: 'width: 300px; text-align: center') do
      t('language.search_language_help_text')
    end
  end

  def search_languages
    # top ten spoken languages
    portal_languages.keys + %w[zh es hi ar bn ru ur id]
  end

  def search_language_selector(id: 'search_language', name: 'search_language', selected: nil)
    render Input::LanguageSelectorComponent.new(id: id, name: name, enable_all: true,
                                                languages: search_languages,
                                                'data-select-input-searchable-value': false,
                                                title: search_language_help_text,
                                                selected: selected&.to_sym)

  end

  def content_languages(submission = nil)
    current_lang = request_lang(submission).downcase
    submission_lang = available_content_languages(submission)

    submission_lang = [current_lang.to_s]  if submission_lang.empty?

    # Transform each language into a select option
    submission_lang = submission_lang.map do |lang|
      code, name = find_language_code_name(lang)
      next nil unless code
      [code, name]
    end.compact

    [submission_lang, current_lang]
  end

  def find_language_code_name(language)
    original_lang = language.to_s.split('/').last.upcase
    lang, country = original_lang.split('-')

    if country
      lang = ISO3166::Country.find_country_by_alpha2(country)
      return nil unless lang

      [original_lang, lang.nationality]
    else
      lang = ISO_639.find(lang.to_s.downcase)
      return nil unless lang

      [lang.alpha2, lang.english_name]
    end
  end

  def content_language_help_text
    content_tag(:div, style: 'width: 350px;') do
      concat content_tag(:div, t('language.content_language_help_text_1'))
      concat(content_tag(:div, class: "mt-1") do
        content_tag(:span, t('language.content_language_help_text_2')) + edit_sub_languages_button
      end)
    end
  end

  def content_language_selector(id: 'content_language', name: 'content_language')
    languages, selected = content_languages
    render Input::LanguageSelectorComponent.new(id: id, name: name, enable_all: true,
                                                languages: languages,
                                                selected: selected || request_lang,
                                                'data-tooltip-interactive-value': true,
                                                'data-select-input-searchable-value': false,
                                                title: content_language_help_text)

  end

  def language_hash(concept_label, multiple: false)
    if concept_label.is_a?(Array)
      return concept_label.first unless multiple
      return concept_label
    end

    return concept_label.to_h.reject { |key, _| %i[links context].include?(key) } if concept_label.is_a?(OpenStruct)

    concept_label
  end

  def sorted_labels(labels)
    Array(labels).sort_by { |label| label['prefLabel'].is_a?(String) ? label['prefLabel'] : label['prefLabel'].last }
  end

  def select_language_label(concept_label, platform_languages = %i[en fr])
    concept_value = nil

    concept = language_hash(concept_label)

    return ['@none', concept] if concept.is_a?(String)

    concept = concept.to_h

    platform_languages.each do |lang|
      if concept[lang]
        concept_value = [lang, concept[lang]]
        break
      end
    end

    concept_value || concept.reject { |k| k.to_s.eql?('@none') }.first || concept.first
  end

  def main_language_label(label)
    select_language_label(label)&.last
  end

  # @param label String | Array | OpenStruct
  def display_in_multiple_languages(label, style_as_badge: false, show_max: 5)
    if label.blank?
      return render Display::AlertComponent.new(message: t('ontology_details.concept.no_preferred_name_for_selected_language'),
                                                type: "warning",
                                                closable: true)
    end

    label = label.to_h.reject { |key, _| %i[links context].include?(key) } if label.is_a?(OpenStruct)

    if label.is_a?(String)
      content_tag(:p, label)
    elsif label.is_a?(Array)
      list_items_component(max_items: show_max) do |r|
        label.map do |x|
          r.with_container { content_tag(:span, x, class: style_as_badge ? 'badge rounded-pill p-2' : '', style: 'font-style: italic; color:var(--primary-color); background-color: var(--light-color);').html_safe }        
        end
      end
    else
      content_tag(:div) do
        raw(label.map do |key, value|
          Array(value).map do |v|
            content_tag(:div, class: 'definition') do
              concat content_tag(:span, v)
              concat content_tag(:span, key.upcase, class: 'badge text-bg-secondary ms-1') unless key.to_s.upcase.eql?('NONE') || key.to_s.upcase.eql?('@NONE')
            end
          end.join
        end.join)
      end
    end
  end

  def selected_language_label(label)
    language_hash(label).values.first
  end
end
