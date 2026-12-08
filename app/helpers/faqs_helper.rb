module FAQsHelper
  # A route written in a FAQ answer, e.g. `{{maps#index}}` or
  # `{{tutorials#show->accounting}}` (controller, action and optional id).
  FAQ_ROUTE_PATTERN = /\{\{([^}]+)\}\}(?!\})/

  # Articles whose title is used as the label of their link.
  TITLED_CONTROLLERS = %w[tutorials blogs].freeze

  # Replaces the routes of a FAQ answer by links, without
  # modifying the given answer.
  #
  # @param answer [String] e.g. "See {{maps#index}}."
  # @param only_path [Boolean] false to get absolute URLs, e.g. in JSON-LD
  # @return [String]
  def parsed_faq_answer(answer, only_path: true)
    answer.gsub(FAQ_ROUTE_PATTERN) { faq_route_link(Regexp.last_match(1), only_path: only_path) }
  end

  private

  # @param route [String] e.g. "tutorials#show->accounting"
  def faq_route_link(route, only_path:)
    controller, action, id = route.split(/#|->/)
    url = url_for(controller: controller, action: action, id: id, only_path: only_path)

    link_to(faq_link_label(controller, id) || url, url)
  end

  # @return [String, nil] the article title, if the route targets one
  def faq_link_label(controller, id)
    return unless id && controller.in?(TITLED_CONTROLLERS)

    controller.classify.constantize.find(id).title
  end
end
