# frozen_string_literal: true

# The acronym of the portal ontology that hosts a class known only by its URI,
# or nil when none does.
#
# SKOS mappings read from an ontology's own content (skos:exactMatch and the
# other *Match properties) reach the UI as external classes: the API never
# looks their target up. Yet the target is often hosted here: THESAGRO's
# "Hibernação" matches AGROVOC's c_3592.
#
# The search index knows every ontology holding the URI, often more than one:
# ASFA and AGROTERMOS reuse AGROVOC's URIs, and the API may rank either first.
# The ontology the URI's namespace names wins, otherwise the first hit does.
#
#   http://aims.fao.org/aos/agrovoc/c_3592  ->  agrovoc  ->  AGROVOC
class HostingOntologyService < ApplicationService
  # Which ontologies hold a URI changes only when one is added or removed
  CACHE_TTL = 1.day

  SEARCH_PARAMS = { require_exact_match: 'true', include: 'prefLabel' }.freeze

  def initialize(uri)
    @uri = uri.to_s
  end

  def call
    return nil unless @uri.start_with?('http://', 'https://')

    # Misses are cached too: most SKOS targets (DBpedia, Wikidata) live nowhere here
    Rails.cache.fetch("hosting_ontology/#{Digest::SHA1.hexdigest(@uri)}", expires_in: CACHE_TTL) do
      pick(hosts)
    end
  rescue StandardError, ApiServerError
    # A failed search is not cached: the next render asks again
    nil
  end

  private

  # Acronyms of the ontologies holding the URI, in the API's rank order
  def hosts
    search.select { |cls| cls.id == @uri }
          .map { |cls| cls.links['ontology'].to_s.split('/').last }
          .uniq
  end

  def search
    page = LinkedData::Client::Models::Class.search(@uri, SEARCH_PARAMS.dup)
    raise StandardError, Array(page.errors).join(', ') if page.errors.present?

    Array(page.collection)
  end

  def pick(acronyms)
    acronyms.find { |acronym| acronym.casecmp?(namespace_name) } || acronyms.first
  end

  # The path segment before the local name: "agrovoc" above
  def namespace_name
    @uri.split('/')[-2].to_s
  end
end
