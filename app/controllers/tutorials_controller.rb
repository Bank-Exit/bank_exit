class TutorialsController < PublicController
  include Articlable
  include ArticleFeedable

  before_action :set_tutorial, only: :show
  before_action :set_coins, only: :show

  # @route GET /fr/tutorials {locale: "fr"} (tutorials_fr)
  # @route GET /es/tutorials {locale: "es"} (tutorials_es)
  # @route GET /de/tutorials {locale: "de"} (tutorials_de)
  # @route GET /it/tutorials {locale: "it"} (tutorials_it)
  # @route GET /en/tutorials {locale: "en"} (tutorials_en)
  # @route GET /tutorials
  def index
    tutorials = Tutorial.all(decorate: true)

    respond_to do |format|
      format.html do
        @highlighted_tutorials, @other_tutorials =
          tutorials.partition(&:highlight?)

        # Collage of the banners of the highlighted tutorials, also shown in
        # the header.
        set_meta_tags helpers.share_image_tags(helpers.image_url('tutorials/collage.jpg'))
      end
      format.atom { @articles = feed_articles(tutorials) }
    end
  end

  # @route GET /fr/tutorials/:id {locale: "fr"} (tutorial_fr)
  # @route GET /es/tutorials/:id {locale: "es"} (tutorial_es)
  # @route GET /de/tutorials/:id {locale: "de"} (tutorial_de)
  # @route GET /it/tutorials/:id {locale: "it"} (tutorial_it)
  # @route GET /en/tutorials/:id {locale: "en"} (tutorial_en)
  # @route GET /tutorials/:id
  def show
    prepare_article_page(@tutorial)
  end

  private

  def set_tutorial
    @tutorial = Tutorial.find(params.expect(:id), decorate: true)
  end

  def set_coins
    @coins = Coin.find_all(@tutorial.coins)
  end
end
