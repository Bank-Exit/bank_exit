require 'test_helper'

class ExtractCategoryTest < ActiveSupport::TestCase
  ALIASES = {
    'doctors' => 'doctor',
    'general' => 'doctor',
    'convenience' => 'grocery',
    'coffee' => 'cafe',
    'bureau_de_change' => 'exchange',
    'hostel' => 'hotel',
    'attraction' => 'theme_park',
    'magnétiseur' => 'magnetizer',
    'informatique' => 'it',
    'jeweller' => 'jewelry',
    'soccer' => 'football',
    'surfing' => 'surf',
    'kitesurfing' => 'surf',
    'dentista' => 'dentist',
    'paediatric_dentistry' => 'dentist',
    'professional_tooth_cleaning' => 'dentist',
    'musical_instrument' => 'music',
    'travel_agent' => 'travel_agency',
    'coworking' => 'coworking_space',
    '10pin' => 'bowling',
    'educational_institution' => 'school',
    'online_shop' => 'online_store',
    'onlineshop' => 'online_store',
    'marketplace' => 'online_store',
    'liquid laundry detergent' => 'laundry',
    'physiotherapie_praxis' => 'physiotherapy',
    'reparaciónes de moviles y tablet' => 'mobile_phone',
    'papeleria' => 'stationery',
    'smoking' => 'tobacco',
    'interior_design' => 'interior_decoration',
    'graphic_design' => 'web_design',
    'flash_frozen_healthy_food' => 'frozen_food',
    'financial' => 'financial_advisor',
    'engineering' => 'engineer',
    'stickerei' => 'embroiderer',
    'cosmetic_skincare' => 'cosmetics',
    'paint' => 'painter',
    'skateboard' => 'skate_shop',
    'skate' => 'skate_shop',
    'ski' => 'skiing',
    'billard' => 'billiards',
    'bake' => 'bakery',
    'Butchery' => 'butcher',
    'catering' => 'caterer',
    'clothing' => 'clothes',
    'roupas' => 'clothes',
    'cosmetic' => 'cosmetics',
    'jewellery' => 'jewelry',
    'libreria_bookstore' => 'books',
    'online store' => 'online_store',
    'loja_de_tênis' => 'shoes',
    'textile manufacturer' => 'textile_manufacturer',
    'pets' => 'pet',
    'animal_grooming' => 'pet_grooming',
    'building construction' => 'construction_company',
    'Construcao' => 'construction_company',
    'consultant' => 'consulting',
    'embroidery' => 'embroiderer',
    'energy_supplier' => 'energy',
    'real_estate_agency' => 'estate_agent',
    'event_management' => 'event_planner',
    'glazier' => 'glaziery',
    'hub_jurídica' => 'lawyer',
    'digital_marketing_agency' => 'marketing',
    'printer' => 'printing',
    'photocopy_and_printing' => 'printing',
    'tradutor' => 'translator',
    'transportation' => 'transport',
    'web_dev_design' => 'web_design',
    'windows' => 'window_construction',
    'produções_audiovisuais' => 'audiovisual_production',
    'prestação_de_serviços_em_ti' => 'it',
    'clínica_médica' => 'clinic',
    'dentistry' => 'dentist',
    'odontologia' => 'dentist',
    'implantodontia' => 'implantology',
    'optometrist' => 'optometry',
    'physiotherapist' => 'physiotherapy',
    'podiatrist' => 'podiatry',
    'fonoaudiologia' => 'speech_therapist',
    'terapia_ocupacional' => 'occupational_therapist',
    'sports_rehab' => 'sports_rehabilitation',
    'psicologia' => 'psychology',
    'psychologist' => 'psychology',
    'psiquiatria_e_saude_mental_/_online' => 'psychiatry',
    'psychotherapy' => 'psychotherapist',
    'counseling' => 'counselling',
    'hypnotherapy' => 'hypnosis',
    'nutrionist' => 'nutrition_counselling',
    'emagrecimento' => 'weight_loss',
    'médecine_alternative' => 'alternative',
    'herbalism' => 'herbalist',
    'masajes' => 'massage',
    'colon_hydrotherapy' => 'colonics',
    'beauty_salon' => 'beauty',
    'esteticista' => 'aesthetician',
    'trampoline' => 'trampoline_park',
    'billards' => 'billiards',
    'bowling_alley' => 'bowling',
    'equastrian' => 'equestrian',
    'fitness_centre' => 'fitness',
    'golf_course' => 'golf',
    'sports_center' => 'sports_centre',
    'kite_surfing' => 'surf',
    'swimming' => 'swimming_pool',
    'apartments' => 'apartment',
    'lavação_de_carro' => 'car_wash',
    'café' => 'cafe',
    'veggie stand' => 'greengrocer',
    'Solar energy equipment supplier' => 'solar_panels',
    'fatos_por_medida' => 'tailor',
    'customised_printed_merchandise_and_designs' => 'printing',
    'prótese' => 'protesi',
    'occupational' => 'occupational_therapist'
  }.freeze

  ExtractCategory::CATEGORY_KEYS.each_with_index do |key, index|
    test "should read the category from #{key} before the next keys" do
      properties = ExtractCategory::CATEGORY_KEYS.drop(index).index_with { "#{it}_category" }

      assert_equal "#{key}_category", ExtractCategory.call(properties)
    end
  end

  test 'should read no category without any key' do
    assert_nil ExtractCategory.call({})
  end

  test 'should keep the first of several categories' do
    assert_equal 'foo', ExtractCategory.call({ 'amenity' => 'foo;bar,baz' })
  end

  test 'should strip whitespace around the first category before merging aliases' do
    assert_equal 'cafe', ExtractCategory.call({ 'amenity' => ' coffee ;bakery' })
  end

  test 'should read the next key instead of a free text' do
    properties = {
      'healthcare:speciality' => '•_exámenes_de_rutina._•_exámenes_especiales_•_serología',
      'healthcare' => 'laboratory'
    }

    assert_equal 'laboratory', ExtractCategory.call(properties)
  end

  test 'should read no category from a free text only' do
    assert_nil ExtractCategory.call({ 'healthcare:speciality' => '• exámenes de rutina.' })
  end

  test 'should read the next key instead of an empty first category' do
    assert_equal 'bakery', ExtractCategory.call({ 'amenity' => ';foo', 'shop' => 'bakery' })
  end

  test 'should read the category from category when the previous keys hold no category' do
    properties = {
      'healthcare:speciality' => '• examens de routine.',
      'amenity' => '',
      'category' => 'bakery'
    }

    assert_equal 'bakery', ExtractCategory.call(properties)
  end

  test 'should keep a category with accents and spaces' do
    assert_equal 'clínica médica', ExtractCategory.call({ 'healthcare' => 'clínica médica' })
  end

  ALIASES.each do |category_alias, category|
    test "should merge #{category_alias} into #{category}" do
      assert_equal category, ExtractCategory.call({ 'shop' => category_alias })
    end
  end

  test 'should merge each alias into a single category' do
    assert_empty aliases.tally.select { |_, count| count > 1 }.keys
  end

  test 'should not merge a category into an alias' do
    assert_empty ExtractCategory::ALIASES_BY_CATEGORY.keys & aliases
  end

  test 'should only contain strings in the aliases' do
    assert_equal [String], [*ExtractCategory::ALIASES_BY_CATEGORY.keys, *aliases].map(&:class).uniq
  end

  private

  def aliases
    ExtractCategory::ALIASES_BY_CATEGORY.values.flatten
  end
end
