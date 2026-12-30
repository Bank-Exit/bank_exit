require 'test_helper'
require 'rake'
require 'tmpdir'

class SitemapTest < ActiveSupport::TestCase
  SITEMAPS = [
    'sitemap.xml.gz', 'sitemap1.xml.gz',
    *I18n.available_locales.map { "sitemap.#{it}.xml.gz" }
  ].freeze

  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?('sitemap:refresh:no_ping')
    @original_public_path = SitemapGenerator::Sitemap.public_path
    @public_path = Dir.mktmpdir('sitemap-test')
    SitemapGenerator::Sitemap.public_path = @public_path
    SitemapGenerator::Sitemap.verbose = false
  end

  teardown do
    SitemapGenerator::Sitemap.public_path = @original_public_path
    FileUtils.remove_entry(@public_path)
  end

  test 'should write the sitemap index and the sitemap of each locale' do
    Rake::Task['sitemap:refresh:no_ping'].invoke

    SITEMAPS.each { assert_path_exists File.join(@public_path, it) }
  end
end
