class GlossariesController < PublicController
  add_breadcrumb proc { I18n.t('application.header.home') }, :root_path
  add_breadcrumb proc { I18n.t('glossaries.show.short_title') }, :glossaries_path

  # @route GET /fr/glossaries {locale: "fr"} (glossaries_fr)
  # @route GET /es/glossaries {locale: "es"} (glossaries_es)
  # @route GET /de/glossaries {locale: "de"} (glossaries_de)
  # @route GET /it/glossaries {locale: "it"} (glossaries_it)
  # @route GET /en/glossaries {locale: "en"} (glossaries_en)
  # @route GET /glossaries
  def show
    glossaries = Glossary.load_from_yaml_file
    @glossaries = glossaries.group_by(&:letter)
    @articles_by_acronym = Glossary.articles_by_acronym
  end
end
