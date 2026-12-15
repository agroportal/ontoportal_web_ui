# frozen_string_literal: true

# app/lib/kgcl defines KGCL::Operations, KGCL::IssueContentGenerator, ...
Rails.autoloaders.main.inflector.inflect('kgcl' => 'KGCL')

# Its renderers are top-level classes, required by KGCL::IssueContentGenerator
Rails.autoloaders.main.ignore(Rails.root.join('app/lib/kgcl/renderers'))
