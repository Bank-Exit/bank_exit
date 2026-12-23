module Glossaries
  # Definition of a term, loaded in the tooltip of the articles which mark it
  # (see `Markdown::PostProcessor#glossary_terms`).
  class TermsController < PublicController
    skip_after_action :record_page_view

    # @route GET /fr/glossary/terms/:id {locale: "fr"} (glossaries_term_fr)
    # @route GET /es/glossary/terms/:id {locale: "es"} (glossaries_term_es)
    # @route GET /de/glossary/terms/:id {locale: "de"} (glossaries_term_de)
    # @route GET /it/glossary/terms/:id {locale: "it"} (glossaries_term_it)
    # @route GET /en/glossary/terms/:id {locale: "en"} (glossaries_term_en)
    # @route GET /glossary/terms/:id
    def show
      @glossary = Glossary.find_by(acronym: params.expect(:id))
      raise ActiveRecord::RecordNotFound unless @glossary

      render layout: false
    end
  end
end
