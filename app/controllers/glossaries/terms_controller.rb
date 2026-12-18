module Glossaries
  # Definition of a term, loaded in the tooltip of the articles which mark it
  # (see `Markdown::PostProcessor#glossary_terms`).
  class TermsController < PublicController
    skip_after_action :record_page_view

    # @route GET /fr/glossaries/terms/:id {locale: "fr"} (glossaries_term_fr)
    # @route GET /es/glossaries/terms/:id {locale: "es"} (glossaries_term_es)
    # @route GET /de/glossaries/terms/:id {locale: "de"} (glossaries_term_de)
    # @route GET /it/glossaries/terms/:id {locale: "it"} (glossaries_term_it)
    # @route GET /en/glossaries/terms/:id {locale: "en"} (glossaries_term_en)
    # @route GET /glossaries/terms/:id
    def show
      @glossary = Glossary.find_by(acronym: params.expect(:id))
      raise ActiveRecord::RecordNotFound unless @glossary

      render layout: false
    end
  end
end
