# frozen_string_literal: true

require 'test_helper'

# The mapping sheet of agroportal/project-management#815, on objects shaped
# like the API answers (CROPUSAGE, AGROVOC and the AgroPortal catalog)
class SchemaOrgTest < ActiveSupport::TestCase
  Models = LinkedData::Client::Models

  INRAE = { name: 'INRAE', agentType: 'organization', homepage: 'https://www.inrae.fr/' }.freeze
  INRAE_NODE = { '@type' => 'Organization', 'name' => 'INRAE', 'url' => 'https://www.inrae.fr/' }.freeze

  test 'describes an ontology as a Dataset' do
    ontology = Models::Ontology.new(values: { name: 'French Crop Usage', acronym: 'CROPUSAGE' })
    submission = Models::OntologySubmission.new(values: {
      URI: 'https://opendata.inrae.fr/fcu-res/3.3',
      homepage: 'http://ontology.inrae.fr/pmwiki.php/Site/FrenchCropUsage',
      alternative: ['FCU'],
      description: 'Crops grown in France, by usage',
      abstract: 'Plantes cultivées en France, par usage',
      keywords: ['crops, vegetable, arboriculture'],
      hasDomain: ['http://aims.fao.org/aos/agrovoc/c_1972'],
      version: '3.3',
      hasLicense: 'https://creativecommons.org/licenses/by/4.0/',
      useGuidelines: 'Cite the thesaurus',
      naturalLanguage: %w[http://lexvo.org/id/iso639-1/en http://lexvo.org/id/iso639-1/fr],
      logo: 'https://example.org/fcu.png',
      hasCreator: [person('Ada Creator')],
      publisher: [agent(INRAE)],
      hasContributor: [person('Bob Contributor')],
      curatedBy: [person('Cy Curator')],
      translator: [person('Di Translator')],
      fundedBy: [agent(INRAE)],
      copyrightHolder: agent(INRAE),
      award: ['Best vocabulary'],
      audience: 'farmers, agronomists',
      coverage: 'France',
      released: '2016-06-22T00:00:00.000+00:00',
      creationDate: '2026-06-01T18:01:08.000+00:00',
      modificationDate: '2024-04-23T00:00:00.000+00:00',
      includedInDataCatalog: %w[https://agroportal.eu https://fairsharing.org],
      dataDump: 'https://data.agroportal.eu/ontologies/CROPUSAGE/download',
      hasOntologyLanguage: 'SKOS',
      identifier: ['https://doi.org/10.15454/QHFTMX'],
      publication: ['https://doi.org/10.3389/frai.2023.1188036'],
      isOfType: 'http://omv.ontoware.org/2005/05/ontology#Vocabulary'
    })

    assert_equal({
      '@context' => 'https://schema.org',
      '@type' => 'Dataset',
      'url' => 'https://opendata.inrae.fr/fcu-res/3.3',
      'sameAs' => 'http://ontology.inrae.fr/pmwiki.php/Site/FrenchCropUsage',
      'name' => 'French Crop Usage',
      'identifier' => %w[CROPUSAGE https://doi.org/10.15454/QHFTMX],
      'alternateName' => %w[CROPUSAGE FCU],
      'description' => 'Crops grown in France, by usage',
      'keywords' => ['crops, vegetable, arboriculture', 'http://aims.fao.org/aos/agrovoc/c_1972'],
      'version' => '3.3',
      'license' => 'https://creativecommons.org/licenses/by/4.0/',
      'usageInfo' => 'Cite the thesaurus',
      'inLanguage' => %w[en fr],
      'image' => 'https://example.org/fcu.png',
      'creator' => [{ '@type' => 'Person', 'name' => 'Ada Creator' }],
      'publisher' => [INRAE_NODE],
      'contributor' => [{ '@type' => 'Person', 'name' => 'Bob Contributor' }],
      'editor' => [{ '@type' => 'Person', 'name' => 'Cy Curator' }],
      'translator' => [{ '@type' => 'Person', 'name' => 'Di Translator' }],
      'funder' => [INRAE_NODE],
      'copyrightHolder' => INRAE_NODE,
      'award' => ['Best vocabulary'],
      'audience' => 'farmers, agronomists',
      'spatialCoverage' => 'France',
      'datePublished' => '2016-06-22T00:00:00.000+00:00',
      'dateCreated' => '2026-06-01T18:01:08.000+00:00',
      'dateModified' => '2024-04-23T00:00:00.000+00:00',
      'includedInDataCatalog' => [{ '@type' => 'DataCatalog', 'url' => 'https://agroportal.eu' },
                                  { '@type' => 'DataCatalog', 'url' => 'https://fairsharing.org' }],
      'distribution' => { '@type' => 'DataDownload',
                          'contentUrl' => 'https://data.agroportal.eu/ontologies/CROPUSAGE/download',
                          'encodingFormat' => 'SKOS' },
      'abstract' => 'Plantes cultivées en France, par usage',
      'citation' => ['https://doi.org/10.3389/frai.2023.1188036'],
      'additionalType' => 'http://omv.ontoware.org/2005/05/ontology#Vocabulary'
    }, SchemaOrg.dataset(ontology, submission))
  end

  # AGROVOC: acronym and name match, its creator is an empty agent
  test 'leaves out blank values and unnamed agents' do
    ontology = Models::Ontology.new(values: { name: 'AGROVOC', acronym: 'AGROVOC' })
    submission = Models::OntologySubmission.new(values: {
      URI: 'http://aims.fao.org/aos/agrovoc/',
      description: '',
      abstract: 'Covers all areas of interest to FAO',
      keywords: [],
      identifier: [],
      hasCreator: [person(nil), 'https://data.agroportal.eu/Agents/2ae73dd0'],
      logo: nil
    })

    assert_equal({
      '@context' => 'https://schema.org',
      '@type' => 'Dataset',
      'url' => 'http://aims.fao.org/aos/agrovoc/',
      'name' => 'AGROVOC',
      'identifier' => ['AGROVOC'],
      'description' => 'Covers all areas of interest to FAO',
      'abstract' => 'Covers all areas of interest to FAO'
    }, SchemaOrg.dataset(ontology, submission))
  end

  test 'describes the portal as a DataCatalog' do
    catalog = Models::SemanticArtefactCatalog.new(values: {
      acronym: 'AgroPortal',
      title: 'AgroPortal, The home of ontologies and semantic artefacts in agri-food and related domains.',
      landingPage: 'http://agroportal.eu',
      description: 'AgroPortal is an open, community-oriented repository of ontologies',
      keyword: %w[agriculture food],
      publisher: [agent(INRAE)],
      identifier: 'https://doi.org/10.17616/R31NJNQH',
      logo: 'https://example.org/agroportal.png',
      license: 'https://opensource.org/licenses/BSD-2-Clause',
      language: ['English'],
      created: '2015-03-01',
      creator: [person('Ada Creator')],
      contributor: [person('Bob Contributor')],
      rightsHolder: agent(INRAE),
      bibliographicCitation: ['https://doi.org/10.1016/j.compag.2017.10.012'],
      # No @type in the API answer, so the client builds an OpenStruct
      fundedBy: [OpenStruct.new(img_src: 'https://agroportal.eu/assets/logos/inrae.png', url: 'https://www.inrae.fr/')],
      accessRights: 'public',
      status: 'production'
    })

    assert_equal({
      '@context' => 'https://schema.org',
      '@type' => 'DataCatalog',
      'name' => 'AgroPortal',
      'url' => 'http://agroportal.eu',
      'description' => 'AgroPortal is an open, community-oriented repository of ontologies',
      'keywords' => %w[agriculture food],
      'isAccessibleForFree' => true,
      'publisher' => [INRAE_NODE],
      'alternateName' => 'AgroPortal, The home of ontologies and semantic artefacts in agri-food and related domains.',
      'identifier' => 'https://doi.org/10.17616/R31NJNQH',
      'image' => 'https://example.org/agroportal.png',
      'license' => 'https://opensource.org/licenses/BSD-2-Clause',
      'inLanguage' => ['English'],
      'dateCreated' => '2015-03-01',
      'creator' => [{ '@type' => 'Person', 'name' => 'Ada Creator' }],
      'contributor' => [{ '@type' => 'Person', 'name' => 'Bob Contributor' }],
      'copyrightHolder' => INRAE_NODE,
      'citation' => ['https://doi.org/10.1016/j.compag.2017.10.012'],
      'funder' => [{ '@type' => 'Organization', 'url' => 'https://www.inrae.fr/' }],
      'conditionsOfAccess' => 'public'
    }, SchemaOrg.data_catalog(catalog))
  end

  private

  def agent(values)
    Models::Agent.new(values: values)
  end

  def person(name)
    agent(name: name, agentType: 'person', homepage: nil)
  end
end
