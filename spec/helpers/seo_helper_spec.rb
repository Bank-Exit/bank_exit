require 'rails_helper'

RSpec.describe SEOHelper do
  describe '#schema_dot_org_breadcrumb_article' do
    subject(:json) { helper.schema_dot_org_breadcrumb_article(article) }

    {
      Blog => %i[blogs_url blog_url],
      Project => %i[projects_url project_url],
      Tutorial => %i[tutorials_url tutorial_url]
    }.each do |model, (index_url, article_url)|
      context "with a #{model.name.downcase}" do
        let(:article) { model.all(decorate: true).first }
        let(:index_name) { I18n.t("application.header.#{model.name.downcase.pluralize}") }

        it { expect(json).to include('@context': 'https://schema.org', '@type': 'BreadcrumbList') }

        it 'lists the home, index and article pages' do
          expect(json[:itemListElement]).to eq [
            { '@type': 'ListItem', position: 1, item: { name: I18n.t('application.header.home'), url: helper.root_url } },
            { '@type': 'ListItem', position: 2, item: { name: index_name, url: helper.public_send(index_url) } },
            { '@type': 'ListItem', position: 3, item: { name: article.title, url: helper.public_send(article_url, article) } }
          ]
        end
      end
    end
  end

  describe '#schema_dot_org_blog' do
    subject(:json) { helper.schema_dot_org_blog(blog) }

    let(:blog) { Blog.all(decorate: true).find(&:video?) }

    it 'describes its video' do
      expect(json[:video]).to eq('@type': 'VideoObject', name: blog.video_title, embedUrl: blog.video_url)
    end
  end
end
