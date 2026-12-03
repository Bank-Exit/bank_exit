# Index and show pages of an `Article` subclass (blogs, projects and
# tutorials), whose routes and header translation are named after the
# controller.
module Articlable
  extend ActiveSupport::Concern

  included do
    add_breadcrumb proc { I18n.t('application.header.home') }, :root_path
    add_breadcrumb proc { I18n.t("application.header.#{controller_name}") }, :"#{controller_name}_path"
  end

  private

  # Adds the breadcrumb and meta tags of the shown article, and sets the
  # previous and next articles of its navigation.
  #
  # @param article [ArticleDecorator]
  def prepare_article_page(article)
    add_breadcrumb article.title, polymorphic_path(article)

    set_meta_tags title: article.title,
                  description: article.overview

    @previous_article, @next_article = article.object.class.neighbors(article)
  end
end
