class BlogsController < PublicController
  include Articlable
  include ArticleFeedable

  before_action :set_blog, only: :show

  # @route GET /fr/blogs {locale: "fr"} (blogs_fr)
  # @route GET /es/blogs {locale: "es"} (blogs_es)
  # @route GET /de/blogs {locale: "de"} (blogs_de)
  # @route GET /it/blogs {locale: "it"} (blogs_it)
  # @route GET /en/blogs {locale: "en"} (blogs_en)
  # @route GET /blogs
  def index
    @blogs = Blog.all(decorate: true)

    respond_to do |format|
      format.html do
        # Collage of the banners of the posts, also shown in the header.
        set_meta_tags helpers.share_image_tags(helpers.image_url('blogs/collage.jpg'))
      end
      format.atom { @articles = feed_articles(@blogs) }
    end
  end

  # @route GET /fr/blogs/:id {locale: "fr"} (blog_fr)
  # @route GET /es/blogs/:id {locale: "es"} (blog_es)
  # @route GET /de/blogs/:id {locale: "de"} (blog_de)
  # @route GET /it/blogs/:id {locale: "it"} (blog_it)
  # @route GET /en/blogs/:id {locale: "en"} (blog_en)
  # @route GET /blogs/:id
  def show
    prepare_article_page(@blog)
  end

  private

  def set_blog
    @blog = Blog.find(params.expect(:id), decorate: true)
  end
end
