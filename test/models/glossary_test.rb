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
end
