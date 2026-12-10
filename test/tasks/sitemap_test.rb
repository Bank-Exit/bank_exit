require 'test_helper'
require 'rake'

class SitemapTest < ActiveSupport::TestCase
  SITEMAPS = ['sitemap.xml.gz', *I18n.available_locales.map { "sitemap.#{it}.xml.gz" }].freeze

  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?('sitemap:refresh:no_ping')
    SitemapGenerator::Sitemap.verbose = false
  end

  # Including the `sitemap1.xml.gz` of the pages out of the locale groups.
  teardown do
    FileUtils.rm_f(Rails.public_path.glob('sitemap*.xml.gz'))
  end

  test 'should write the sitemap index and the sitemap of each locale' do
    Rake::Task['sitemap:refresh:no_ping'].invoke

    SITEMAPS.each { assert_path_exists Rails.public_path.join(it) }
  end
end
