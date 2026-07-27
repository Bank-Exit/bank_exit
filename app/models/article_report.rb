class ArticleReport
  include ActiveModel::Model
  include ActiveModel::Attributes
  include WithCaptcha

  # @return [Tutorial, Blog, Project] the reported article, set by the
  #   controller and never from the form params
  attr_accessor :article

  attribute :title, :string
  attribute :description, :string
  captcha :nickname

  validates :article, presence: true
  validates :title, presence: true
  validates :description, presence: true
end
