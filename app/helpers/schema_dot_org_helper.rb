# Schema.org data of the site and its lists, read by the search engines. See
# also {SchemaDotOrgArticlesHelper} and {SchemaDotOrgPlacesHelper}.
module SchemaDotOrgHelper
  def schema_dot_org_organization
    {
      '@context': 'https://schema.org',
      '@type': 'Organization',
      name: SEOHelper::ORGANIZATION_NAME,
      url: root_url,
      logo: asset_url(logo_by_locale),
      founder: {
        '@type': 'Person',
        name: 'Pierre'
      },
      foundingDate: Date.new(2022, 1, 1),
      sameAs: [
        'https://x.com/SortieDeBanque',
        'https://x.com/Bank_Exit',
        'https://www.youtube.com/@sortiedebanque',
        'https://t.me/SortieDeBanque',
        'https://odysee.com/@SortieDeBanque:c',
        'https://www.instagram.com/sortiedebanque/',
        'https://www.tiktok.com/@sortiedebanque',
        'https://facebook.com/sortiedebanque'
      ]
    }
  end

  # @param article [ArticleDecorator] blog, project or tutorial
  def schema_dot_org_breadcrumb_article(article)
    index = article.object.class

    schema_dot_org_breadcrumb(
      [I18n.t('application.header.home'), root_url],
      [I18n.t("application.header.#{index.model_name.route_key}"), polymorphic_url(index)],
      [article.title, polymorphic_url(article)]
    )
  end

  # @param items [Array<(String, String)>] name and URL of each item
  def schema_dot_org_breadcrumb(*items)
    {
      '@context': 'https://schema.org',
      '@type': 'BreadcrumbList',
      itemListElement: items.map.with_index(1) do |(name, url), position|
        {
          '@type': 'ListItem',
          position: position,
          item: { name: name, url: url }
        }
      end
    }
  end

  # @param merchants [Array<MerchantDecorator>] merchants of the current page
  def schema_dot_org_merchants_list(merchants)
    {
      '@context': 'https://schema.org',
      '@type': 'ItemList',
      itemListElement: merchants.map.with_index(1) do |merchant, position|
        {
          '@type': 'ListItem',
          position: position,
          name: merchant.name,
          url: merchant_url(merchant)
        }
      end
    }
  end

  def schema_dot_org_faq(faqs)
    json = {
      '@context': 'https://schema.org',
      '@type': 'FAQPage',
      name: I18n.t('faqs.show.title'),
      mainEntity: []
    }

    faqs.each do |faq|
      text = []
      faq.content.each do |paragraph|
        answer = paragraph['answer']
        if answer.is_a?(String)
          text << answer
        elsif answer.is_a?(Array)
          text << answer.join(' ')
        end
      end

      json[:mainEntity] << {
        '@type': 'Question',
        name: faq.question,
        acceptedAnswer: {
          '@type': 'Answer',
          text: parsed_faq_answer(text.join(' '), only_path: false)
        }
      }
    end

    json
  end

  # @param glossaries [Array<Glossary>]
  def schema_dot_org_glossary(glossaries)
    {
      '@context': 'https://schema.org',
      '@type': 'DefinedTermSet',
      name: I18n.t('glossaries.show.title'),
      description: I18n.t('glossaries.show.description'),
      url: glossaries_url,
      inLanguage: I18n.locale,
      hasDefinedTerm: glossaries.map { schema_dot_org_defined_term(it) }
    }
  end

  # Schema.org data of the guided journeys page: each objective is a HowTo
  # whose steps are the actions of the parcours and whose tools are the
  # articles of the collective to read.
  #
  # @param audiences [Array<Hash>] the structure built by {JourneyPresenter}
  def schema_dot_org_journeys(audiences)
    {
      '@context': 'https://schema.org',
      '@graph': audiences.flat_map { |audience| schema_dot_org_howtos(audience) }
    }
  end

  private

  def schema_dot_org_howtos(audience)
    audience[:objectives].map do |objective|
      name = I18n.t("journeys.show.objectives.#{objective[:key]}")
      schema_dot_org_howto(name, objective[:steps])
    end
  end

  def schema_dot_org_howto(name, steps)
    {
      '@type': 'HowTo',
      name: name,
      inLanguage: I18n.locale,
      step: steps.map { |step| schema_dot_org_howto_step(step) },
      tool: schema_dot_org_howto_tools(steps)
    }
  end

  # A step links to its article when it targets exactly one article.
  def schema_dot_org_howto_step(step)
    json = {
      '@type': 'HowToStep',
      name: I18n.t("journeys.show.steps.#{step[:key]}")
    }

    links = step[:alternatives].flatten.select { |link| link[:record] }
    json[:url] = schema_dot_org_journey_url(links.first) if links.one?

    json
  end

  # The distinct articles read during the HowTo, with the absolute URL of
  # their section when the parcours targets one.
  def schema_dot_org_howto_tools(steps)
    steps.flat_map { |step| step[:alternatives].flatten }
         .select { |link| link[:record] }
         .uniq { |link| link[:record].identifier }
         .map do |link|
           {
             '@type': 'HowToTool',
             name: link[:record].title,
             url: schema_dot_org_journey_url(link)
           }
         end
  end

  # Absolute URL of a link of the journeys, with the anchor of its section.
  def schema_dot_org_journey_url(link)
    polymorphic_url(link[:record], anchor: journey_anchor(link))
  end

  # @param glossary [Glossary]
  def schema_dot_org_defined_term(glossary)
    json = {
      '@type': 'DefinedTerm',
      name: glossary.acronym,
      description: glossary.description.join(' '),
      url: glossaries_url(anchor: glossary.acronym)
    }

    json[:alternateName] = glossary.alternate_names if glossary.alternate_names.any?

    json
  end
end
