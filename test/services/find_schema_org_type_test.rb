require 'test_helper'

class FindSchemaOrgTypeTest < ActiveSupport::TestCase
  {
    'restaurant' => 'Restaurant',
    'fast_food' => 'FastFoodRestaurant',
    'cafe' => 'CafeOrCoffeeShop',
    'bar' => 'BarOrPub',
    'pub' => 'BarOrPub',
    'supermarket' => 'GroceryStore',
    'grocery' => 'GroceryStore',
    'farm' => 'GroceryStore',
    'pastry' => 'Bakery',
    'bakery' => 'Bakery',
    'confectionery' => 'Bakery',
    'florist' => 'Florist',
    'alcohol' => 'LiquorStore',
    'wine' => 'LiquorStore',
    'veterinary' => 'VeterinaryCare',
    'dentist' => 'Dentist',
    'doctor' => 'Physician',
    'optician' => 'Optician',
    'medical_supply' => 'MedicalBusiness',
    'laundry' => 'DryCleaningOrLaundry',
    'beauty' => 'BeautySalon',
    'atm' => 'AutomatedTeller',
    'bank' => 'BankOrCreditUnion',
    'exchange' => 'FinancialService',
    'payment_terminal' => 'FinancialService',
    'money_transfer' => 'FinancialService',
    'hotel' => 'Hotel',
    'guest_house' => 'BedAndBreakfast',
    'bed and breakfast' => 'BedAndBreakfast',
    'motel' => 'Motel',
    'apartment' => 'VacationRental',
    'chalet' => 'VacationRental',
    'camp_site' => 'Campground',
    'toys' => 'ToyStore',
    'games' => 'ToyStore',
    'model' => 'ToyStore',
    'theme_park' => 'AmusementPark',
    'car_repair' => 'AutoRepair',
    'car_parts' => 'AutoPartsStore',
    'car_rental' => 'AutoRental',
    'it' => 'ComputerStore',
    'hardware' => 'HardwareStore',
    'computer' => 'ComputerStore',
    'electrician' => 'Electrician',
    'electronics_repair' => 'ElectronicsStore',
    'electrics' => 'ElectronicsStore',
    'video_games' => 'HobbyShop',
    'mobile_phone' => 'MobilePhoneStore',
    'telecommunication' => 'MobilePhoneStore',
    'camera' => 'ElectronicsStore',
    'photo' => 'Store',
    'books' => 'BookStore',
    'library' => 'Library',
    'kindergarten' => 'ChildCare',
    'dancing_school' => 'EducationalOrganization',
    'bag' => 'Store',
    'bicycle_repair_station' => 'BikeStore',
    'garden_centre' => 'GardenStore',
    'clothes' => 'ClothingStore',
    'jewelry' => 'JewelryStore',
    'estate_agent' => 'RealEstateAgent',
    'financial_advisor' => 'FinancialService',
    'bowling' => 'BowlingAlley',
    'fitness' => 'ExerciseGym',
    'plumber' => 'Plumber',
    'lawyer' => 'Attorney',
    'notary' => 'Notary',
    'media' => 'NewsMediaOrganization',
    'association' => 'Organization',
    'beachvolleyball' => 'SportsClub',
    'clothing' => 'ClothingStore',
    'foobar' => 'LocalBusiness',
    nil => 'LocalBusiness'
  }.each do |category, type|
    test "should find the #{type} type for the category #{category.inspect}" do
      assert_equal type, FindSchemaOrgType.call(category)
    end
  end

  test 'should map each category to a single type' do
    assert_empty categories.tally.select { |_, count| count > 1 }.keys
  end

  test 'should not use the merchant categories merged by ExtractCategory' do
    assert_empty (categories - directory_categories) & ExtractCategory::CATEGORIES_BY_ALIAS.keys
  end

  test 'should map every merchant category with an icon' do
    assert_empty MerchantIcon::CATEGORIES_BY_ICON.values.flatten - categories
  end

  test 'should map every translated merchant category' do
    assert_empty I18n.t('categories', locale: :en).keys.map(&:to_s) - categories
  end

  test 'should map every directory category' do
    assert_empty directory_categories - categories
  end

  test 'should only contain strings' do
    assert_equal [String], [*FindSchemaOrgType::CATEGORIES_BY_TYPE.keys, *categories].map(&:class).uniq
  end

  private

  def categories
    FindSchemaOrgType::CATEGORIES_BY_TYPE.values.flatten
  end

  def directory_categories
    I18n.t('directories_categories', locale: :en).keys.map(&:to_s)
  end
end
