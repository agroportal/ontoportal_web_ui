# frozen_string_literal: true

# Color theme ($UI_THEME) and the stylesheets every layout links, in
# cascade order:
#
#   jquery-ui.css, flag-icon.css  gem stylesheets, built by Sprockets
#   application.css               Dart Sass, application.sass.scss
#   themes/<theme>.css            Dart Sass, themes/<theme>/main.scss
#
# Theme colors are CSS custom properties keyed on <html data-theme>,
# see variables.scss.
module ThemeHelper
  # Dart Sass can't load stylesheets shipped in gems
  GEM_STYLESHEETS = %w[jquery-ui flag-icon].freeze

  # Themes with their own stylesheet: keep in sync with build:css in package.json
  THEME_STYLESHEETS = %w[agroportal bioportal ontoportal stageportal].freeze

  private_constant :GEM_STYLESHEETS, :THEME_STYLESHEETS

  def ui_theme
    $UI_THEME.to_s.parameterize
  end

  def stylesheet_tags
    sheets = GEM_STYLESHEETS + ['application']
    sheets << "themes/#{ui_theme}" if THEME_STYLESHEETS.include?(ui_theme)

    stylesheet_link_tag(*sheets)
  end
end
