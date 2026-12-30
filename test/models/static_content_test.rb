require 'test_helper'

class StaticContentTest < ActiveSupport::TestCase
  test 'should cache the rendered template per locale' do
    article = Article.new(identifier: 'example')
    calls = []
    renderer = Object.new
    renderer.define_singleton_method(:render) do |**|
      calls << I18n.locale
      I18n.locale.to_s
    end

    stub_method(ApplicationController, :renderer, ->(*) { renderer }) do
      assert_equal 'en', I18n.with_locale(:en) { article.render_template }
      assert_equal 'fr', I18n.with_locale(:fr) { article.render_template }
      assert_equal 'en', I18n.with_locale(:en) { article.render_template }
      assert_equal 'fr', I18n.with_locale(:fr) { article.render_template }
    end

    assert_equal %i[en fr], calls
  end
end
