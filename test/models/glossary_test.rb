require 'test_helper'

class GlossaryTest < ActiveSupport::TestCase
  I18n.available_locales.each do |locale|
    # An unquoted sentence with a colon would be loaded as a hash.
    test "should describe each term with sentences in #{locale}" do
      glossaries = I18n.with_locale(locale) { Glossary.load_from_yaml_file }

      glossaries.each do |glossary|
        assert_predicate glossary.description, :present?, glossary.acronym
        assert_empty glossary.description.grep_v(String), glossary.acronym
      end
    end

    test "should give a unique anchor to each term in #{locale}" do
      acronyms = I18n.with_locale(locale) { Glossary.load_from_yaml_file }.map(&:acronym)

      assert_equal acronyms.uniq, acronyms
    end
  end

  test 'should give the original then the translated full title as alternate names' do
    glossary = Glossary.new(acronym: 'VPN', original_full_title: 'Virtual Private Network',
                            translated_full_title: 'Réseau privé virtuel')

    assert_equal ['Virtual Private Network', 'Réseau privé virtuel'], glossary.alternate_names
  end

  test 'should have no alternate names without full titles' do
    assert_empty Glossary.new(acronym: 'Node').alternate_names
  end

  test 'should find a term by its acronym in the current locale' do
    I18n.with_locale(:en) do
      assert_equal 'ECB', Glossary.find_by(acronym: 'ECB').acronym
      assert_nil Glossary.find_by(acronym: 'BCE')
    end
  end

  test 'should list the projects, blogs and tutorials marking each term' do
    articles_by_acronym = I18n.with_locale(:fr) { Glossary.articles_by_acronym }

    assert_includes articles_by_acronym['JSON'].map(&:identifier), 'coinadoptionscore'
    assert_equal %w[Blog Project Tutorial], articles_by_acronym.values.flatten.map { it.object.class.name }.uniq.sort
  end

  test 'should list an article once by term' do
    articles_by_acronym = I18n.with_locale(:fr) { Glossary.articles_by_acronym }

    articles_by_acronym.each do |acronym, articles|
      paths = articles.map { [it.object.class, it.identifier] }

      assert_equal paths.uniq, paths, acronym
    end
  end

  test 'should list the articles shown in the default locale' do
    articles_by_acronym = I18n.with_locale(:de) { Glossary.articles_by_acronym }

    assert_includes articles_by_acronym['JSON'].map(&:identifier), 'coinadoptionscore'
  end

  # A template without locale, such as a partial, is shown in every locale.
  Rails.root.glob('app/views/{blogs,projects,tutorials}/**/*.md').each do |path|
    template = path.relative_path_from(Rails.root)
    locales = Array(template.basename.to_s[/\.(\w{2})\.html\.md\z/, 1] || I18n.available_locales)

    test "should define the glossary terms marked in #{template}" do
      marked_acronyms = path.read.scan(Markdown::PostProcessor::GLOSSARY_TERM).map { it.first.strip }

      locales.each do |locale|
        acronyms = I18n.with_locale(locale) { Glossary.load_from_yaml_file.map(&:acronym) }

        assert_empty marked_acronyms - acronyms, "#{template} in #{locale}"
      end
    end
  end
end
