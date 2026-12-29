class JourneysController < PublicController
  # @route GET /fr/journey {locale: "fr"} (journey_fr)
  # @route GET /es/journey {locale: "es"} (journey_es)
  # @route GET /de/journey {locale: "de"} (journey_de)
  # @route GET /it/journey {locale: "it"} (journey_it)
  # @route GET /en/journey {locale: "en"} (journey_en)
  # @route GET /journey
  def show
    add_breadcrumb t('application.header.home'), root_path
    add_breadcrumb t('.title')

    @journey = JourneyPresenter.new
    @levels = Questions::BuildLevels.call
  end
end
