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

  private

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
