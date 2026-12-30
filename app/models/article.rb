class Article < StaticContent
  LEVELS = %i[beginner intermediate expert].freeze
  CONTENT_ORIGINS = %i[human transcript ai_assisted ai_generated].freeze

  attribute :identifier, :string
  attribute :title, :string
  attribute :short_title, :string
  attribute :author, :string
  attribute :overview, :string
  attribute :created_at, :date
  attribute :highlight, :boolean, default: false
  attribute :time, :integer
  attribute :content_origin, :string, default: 'human'
  attr_writer :level

  validates :content_origin, inclusion: {
    in: CONTENT_ORIGINS.map(&:to_s)
  }

  def human?
    content_origin == 'human'
  end

  def level
    return nil unless model[:level]

    LEVELS[model[:level]]
  end

  def highlight?
    highlight == true
  end

  def logo?
    Rails.root.join("app/assets/images/#{logo}").exist?
  end

  # Image shared on the social networks (Open Graph and X).
  def share_image
    logo
  end

  def share_image?
    Rails.root.join("app/assets/images/#{share_image}").exist?
  end

  # Whether the article has a wide banner shown behind its title.
  # Overridden by `Illustrated` for articles with a `banner.jpg` file.
  def banner?
    false
  end

  # Read from the source of the template, faster than rendering it.
  #
  # @return [Array<String>] acronyms of the glossary terms marked in the
  #   article (see `Markdown::PostProcessor#glossary_terms`)
  def glossary_acronyms
    marks = template_source.scan(Markdown::PostProcessor::GLOSSARY_TERM)

    marks.map { |acronym, _label| acronym.strip }.uniq
  end

  def video?
    video_figure.present?
  end

  def video_url
    video_figure
      &.at_css('iframe')
      &.[]('src')
  end

  def video_title
    text = video_figure&.at_css('figcaption span')&.text
    text&.strip&.presence
  end

  private

  def video_figure
    @video_figure ||= begin
      doc = Nokogiri::HTML.fragment(render_template)

      doc.css('figure').find do |figure|
        iframe = figure.at_css('iframe')
        iframe && iframe['src']&.include?('youtube.com/embed')
      end
    end
  end
end
