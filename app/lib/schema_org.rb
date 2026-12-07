# frozen_string_literal: true

# Describes portal pages with schema.org, embedded as JSON-LD for search
# engines and FAIR harvesters. Mapping sheet: agroportal/project-management#815
#
#   home page       catalog (API root)            => DataCatalog
#   ontology page   ontology + latest submission  => Dataset
#
# Values pass as stored; blank ones are dropped.
module SchemaOrg
  CONTEXT = 'https://schema.org'

  DATASET = 'Dataset'
  DATA_CATALOG = 'DataCatalog'
  DATA_DOWNLOAD = 'DataDownload'
  PERSON = 'Person'
  ORGANIZATION = 'Organization'

  # Agent#agentType of an organization; any other agent is a person
  ORGANIZATION_AGENT = 'organization'

  # No catalog property says it (sheet: NA): OntoPortal catalogs are free
  ACCESSIBLE_FOR_FREE = true

  class << self
    # Sheet rows "Dataset", commented with their AgroPortal property
    def dataset(ontology, submission)
      {
        '@context' => CONTEXT,
        '@type' => DATASET,
        'url' => submission.URI,                                  # omv:URI
        'sameAs' => submission.homepage,                          # foaf:homepage
        'name' => ontology.name,                                  # omv:name
        'identifier' => identifiers(ontology, submission),        # omv:acronym + dcterms:identifier
        'alternateName' => alternate_names(ontology, submission), # omv:acronym + dcterms:alternative
        'description' => description(submission),                # omv:description, else dcterms:abstract
        'keywords' => keywords(submission),                       # omv:keywords + omv:hasDomain
        'version' => submission.version,                          # omv:version
        'license' => submission.hasLicense,                       # omv:hasLicense
        'usageInfo' => submission.useGuidelines,                  # cc:useGuidelines
        'inLanguage' => languages(submission.naturalLanguage),    # omv:naturalLanguage
        'image' => submission.logo,                               # foaf:logo
        'creator' => agents(submission.hasCreator),               # omv:hasCreator
        'publisher' => agents(submission.publisher),              # dcterms:publisher
        'contributor' => agents(submission.hasContributor),       # omv:hasContributor
        'editor' => agents(submission.curatedBy),                 # pav:curatedBy
        'translator' => agents(submission.translator),            # schema:translator
        'funder' => agents(submission.fundedBy),                  # foaf:fundedBy
        'copyrightHolder' => agent(submission.copyrightHolder),   # schema:copyrightHolder
        'award' => submission.award,                              # schema:award
        'audience' => submission.audience,                        # dcterms:audience
        'spatialCoverage' => submission.coverage,                 # dcterms:coverage
        'datePublished' => submission.released,                   # bpm:released
        'dateCreated' => submission.creationDate,                 # bpm:creationDate
        'dateModified' => submission.modificationDate,            # omv:modificationDate
        'includedInDataCatalog' => catalogs(submission),          # schema:includedInDataCatalog
        'distribution' => distribution(submission),               # void:dataDump, omv:hasOntologyLanguage

        # Beyond the sheet: submission fields with a 1:1 schema.org property.
        # dcterms:identifier, mostly DOIs, joins the acronym in identifier.
        'abstract' => submission.abstract,                        # dcterms:abstract
        'citation' => submission.publication,                     # bpm:publication
        'additionalType' => submission.isOfType                   # omv:isOfType
      }.compact_blank
    end

    # Sheet rows "DataCatalog", commented with their AgroPortal property
    def data_catalog(catalog)
      {
        '@context' => CONTEXT,
        '@type' => DATA_CATALOG,
        'name' => catalog.acronym,                        # omv:acronym
        'url' => catalog.landingPage,                     # dcat:landingPage
        'description' => catalog.description,             # dcterms:description
        'keywords' => catalog.keyword,                    # dcat:keyword
        'isAccessibleForFree' => ACCESSIBLE_FOR_FREE,     # NA
        'publisher' => agents(catalog.publisher),         # dcterms:publisher

        # Beyond the sheet: catalog fields with a 1:1 schema.org property.
        # mod:status (creativeWorkStatus) left out on purpose; logo is no
        # CreativeWork property, so foaf:logo goes to image as for a Dataset.
        'alternateName' => catalog.title,                 # dcterms:title
        'identifier' => catalog.identifier,               # dcterms:identifier
        'image' => catalog.logo,                          # foaf:logo
        'license' => catalog.license,                     # dcterms:license
        'inLanguage' => languages(catalog.language),      # dcterms:language
        'dateCreated' => catalog.created,                 # dcterms:created
        'creator' => agents(catalog.creator),             # dcterms:creator
        'contributor' => agents(catalog.contributor),     # dcterms:contributor
        'copyrightHolder' => agent(catalog.rightsHolder), # dcterms:rightsHolder
        'citation' => catalog.bibliographicCitation,      # dcterms:bibliographicCitation
        'funder' => funders(catalog),                     # foaf:fundedBy
        'conditionsOfAccess' => catalog.accessRights      # dcterms:accessRights
      }.compact_blank
    end

    private

    # The name is no alternate name: AGROVOC's acronym is its name
    def alternate_names(ontology, submission)
      ([ontology.acronym] + Array(submission.alternative)).uniq - [ontology.name]
    end

    # CROPUSAGE => ["CROPUSAGE", "https://doi.org/10.15454/QHFTMX"]
    def identifiers(ontology, submission)
      ([ontology.acronym] + Array(submission.identifier)).uniq
    end

    def description(submission)
      submission.description.presence || submission.abstract
    end

    # Subjects are URIs, which schema.org keywords accept
    def keywords(submission)
      (Array(submission.keywords) + Array(submission.hasDomain)).uniq
    end

    # inLanguage takes BCP 47 codes: http://lexvo.org/id/iso639-1/fr => fr.
    # Names pass as stored: the catalog says "English".
    def languages(values)
      Array(values).map { |value| value.to_s.split('/').last }
    end

    def agents(values)
      Array(values).filter_map { |value| agent(value) }
    end

    # Agent => { "@type" => "Organization", "name" => "INRAE", "url" => "https://www.inrae.fr/" }
    # Unnamed agents and bare agent URIs give nil.
    def agent(value)
      name = value.try(:name)
      return if name.blank?

      type = value.agentType == ORGANIZATION_AGENT ? ORGANIZATION : PERSON
      { '@type' => type, 'name' => name, 'url' => value.homepage }.compact_blank
    end

    # The catalog lists its funders as logo links, without names:
    # { img_src: "https://agroportal.eu/assets/logos/.../inrae.png", url: "https://www.inrae.fr/" }
    def funders(catalog)
      urls = Array(catalog.fundedBy).filter_map { |funder| funder.try(:url).presence }
      urls.map { |url| { '@type' => ORGANIZATION, 'url' => url } }
    end

    # The submission lists catalog URLs: https://fairsharing.org
    def catalogs(submission)
      Array(submission.includedInDataCatalog).map { |url| { '@type' => DATA_CATALOG, 'url' => url } }
    end

    def distribution(submission)
      return if submission.dataDump.blank?

      { '@type' => DATA_DOWNLOAD,
        'contentUrl' => submission.dataDump,
        'encodingFormat' => submission.hasOntologyLanguage }.compact_blank
    end
  end
end
