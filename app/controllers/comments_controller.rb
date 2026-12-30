class CommentsController < PublicController
  rate_limit_submissions

  include Commentable

  turbo_stream_only :new, fallback: -> { @commentable }

  # @route GET /fr/merchants/:merchant_id/comments {locale: "fr"} (merchant_comments_fr)
  # @route GET /es/merchants/:merchant_id/comments {locale: "es"} (merchant_comments_es)
  # @route GET /de/merchants/:merchant_id/comments {locale: "de"} (merchant_comments_de)
  # @route GET /it/merchants/:merchant_id/comments {locale: "it"} (merchant_comments_it)
  # @route GET /en/merchants/:merchant_id/comments {locale: "en"} (merchant_comments_en)
  # @route GET /merchants/:merchant_id/comments
  # @route GET /fr/directory/:directory_id/comments {locale: "fr"} (directory_comments_fr)
  # @route GET /es/directory/:directory_id/comments {locale: "es"} (directory_comments_es)
  # @route GET /de/directory/:directory_id/comments {locale: "de"} (directory_comments_de)
  # @route GET /it/directory/:directory_id/comments {locale: "it"} (directory_comments_it)
  # @route GET /en/directory/:directory_id/comments {locale: "en"} (directory_comments_en)
  # @route GET /directory/:directory_id/comments
  def index
    authorize! Comment

    @pagy, @comments = pagy(:offset, @commentable.comments.by_recency, limit: 5)
  end

  # @route GET /fr/merchants/:merchant_id/comments/new {locale: "fr"} (new_merchant_comment_fr)
  # @route GET /es/merchants/:merchant_id/comments/new {locale: "es"} (new_merchant_comment_es)
  # @route GET /de/merchants/:merchant_id/comments/new {locale: "de"} (new_merchant_comment_de)
  # @route GET /it/merchants/:merchant_id/comments/new {locale: "it"} (new_merchant_comment_it)
  # @route GET /en/merchants/:merchant_id/comments/new {locale: "en"} (new_merchant_comment_en)
  # @route GET /merchants/:merchant_id/comments/new
  # @route GET /fr/directory/:directory_id/comments/new {locale: "fr"} (new_directory_comment_fr)
  # @route GET /es/directory/:directory_id/comments/new {locale: "es"} (new_directory_comment_es)
  # @route GET /de/directory/:directory_id/comments/new {locale: "de"} (new_directory_comment_de)
  # @route GET /it/directory/:directory_id/comments/new {locale: "it"} (new_directory_comment_it)
  # @route GET /en/directory/:directory_id/comments/new {locale: "en"} (new_directory_comment_en)
  # @route GET /directory/:directory_id/comments/new
  def new
    authorize! Comment

    @comment = @commentable.comments.new(rating: nil)
  end

  # @route POST /fr/merchants/:merchant_id/comments {locale: "fr"} (merchant_comments_fr)
  # @route POST /es/merchants/:merchant_id/comments {locale: "es"} (merchant_comments_es)
  # @route POST /de/merchants/:merchant_id/comments {locale: "de"} (merchant_comments_de)
  # @route POST /it/merchants/:merchant_id/comments {locale: "it"} (merchant_comments_it)
  # @route POST /en/merchants/:merchant_id/comments {locale: "en"} (merchant_comments_en)
  # @route POST /merchants/:merchant_id/comments
  # @route POST /fr/directory/:directory_id/comments {locale: "fr"} (directory_comments_fr)
  # @route POST /es/directory/:directory_id/comments {locale: "es"} (directory_comments_es)
  # @route POST /de/directory/:directory_id/comments {locale: "de"} (directory_comments_de)
  # @route POST /it/directory/:directory_id/comments {locale: "it"} (directory_comments_it)
  # @route POST /en/directory/:directory_id/comments {locale: "en"} (directory_comments_en)
  # @route POST /directory/:directory_id/comments
  def create
    authorize! Comment

    @comment = @commentable.comments.new(comment_params) do |model|
      model.language = I18n.locale
    end

    if spam?(@comment.nickname)
      flash.now[:notice] = t('.notice')
      head :ok
    elsif @comment.save
      flash.now[:notice] = t('.notice')
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def comment_params
    params.expect(comment: %i[content rating pseudonym affidavit nickname])
  end
end
