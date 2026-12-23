class RisksController < PublicController
  # @route GET /fr/risks {locale: "fr"} (risks_fr)
  # @route GET /es/risks {locale: "es"} (risks_es)
  # @route GET /de/risks {locale: "de"} (risks_de)
  # @route GET /it/risks {locale: "it"} (risks_it)
  # @route GET /en/risks {locale: "en"} (risks_en)
  # @route GET /risks
  def index
    add_breadcrumb t('application.header.home'), root_path
    add_breadcrumb t('.title')
  end
end
