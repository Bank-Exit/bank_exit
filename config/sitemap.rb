url_options = Rails.application.routes.default_url_options
protocol = url_options[:protocol] ||
           (Rails.application.config.force_ssl ? 'https' : 'http')
url_options = url_options.merge(protocol: protocol)
host = url_options[:host]
host = "#{host}:#{url_options[:port]}" if url_options[:port]

options = {
  default_host: "#{protocol}://#{host}",
  include_root: false
}

SitemapGenerator::Sitemap.create(**options) do
  # URLs of a page in each locale, e.g. `alternates.call(:faq)`, or
  # `alternates.call(:blog, blog.identifier, locales: blog.translated_locales)`
  # for an article only translated in some locales.
  alternates = lambda do |route, *route_args, locales: I18n.available_locales|
    locales.map do |alternate_locale|
      url = I18n.with_locale(alternate_locale) do
        public_send(
          "#{route}_url", *route_args, locale: alternate_locale.to_s, **url_options
        )
      end

      { href: url, lang: alternate_locale.to_s }
    end
  end

  I18n.available_locales.each do |locale|
    I18n.with_locale(locale) do
      group(filename: "sitemap.#{locale}") do
        add root_path, priority: 1, alternates: alternates.call(:root)
        add maps_path, changefreq: 'daily', priority: 1, alternates: alternates.call(:maps)
        add journey_path, priority: 1, alternates: alternates.call(:journey)
        add faq_path, alternates: alternates.call(:faq)
        add risks_path, alternates: alternates.call(:risks)
        add media_path, alternates: alternates.call(:media)
        add local_groups_path, alternates: alternates.call(:local_groups)
        add collective_path, alternates: alternates.call(:collective)
        add ecosystem_path, alternates: alternates.call(:ecosystem)
        add statistics_path, changefreq: 'daily', alternates: alternates.call(:statistics)
        add glossaries_path, alternates: alternates.call(:glossaries)
        add new_merchant_proposal_path, alternates: alternates.call(:new_merchant_proposal)

        Merchant.available.find_each do |merchant|
          add merchant_path(merchant), alternates: alternates.call(:merchant, merchant)
        end

        add countries_path, alternates: alternates.call(:countries)

        Merchant.countries_with_page.each do |country|
          add country_path(country.downcase), alternates: alternates.call(:country, country.downcase)
        end

        add directories_path, priority: 1, alternates: alternates.call(:directories)
        add new_directory_path, changefreq: 'yearly', alternates: alternates.call(:new_directory)

        Directory.enabled.find_each do |directory|
          add directory_path(directory), alternates: alternates.call(:directory, directory)
        end

        add projects_path, priority: 1, alternates: alternates.call(:projects)

        projects = Project.all
        projects.each do |project|
          next unless locale.in?(project.translated_locales)

          add project_path(project.identifier),
              alternates: alternates.call(:project, project.identifier, locales: project.translated_locales)
        end

        add blogs_path, alternates: alternates.call(:blogs)

        blogs = Blog.all
        blogs.each do |blog|
          next unless locale.in?(blog.translated_locales)

          add blog_path(blog.identifier),
              alternates: alternates.call(:blog, blog.identifier, locales: blog.translated_locales)
        end

        add tutorials_path, alternates: alternates.call(:tutorials)

        tutorials = Tutorial.all
        tutorials.each do |tutorial|
          next unless locale.in?(tutorial.translated_locales)

          add tutorial_path(tutorial.identifier),
              alternates: alternates.call(:tutorial, tutorial.identifier, locales: tutorial.translated_locales)
        end
      end
    end
  end

  add license_path
end
