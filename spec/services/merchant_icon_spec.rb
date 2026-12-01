require 'rails_helper'

RSpec.describe MerchantIcon do
  subject { described_class.call(category) }

  describe '#call' do
    context 'when category is :restaurant' do
      let(:category) { 'restaurant' }

      it { is_expected.to eq 'restaurant' }
    end

    context 'when category is :fast_food' do
      let(:category) { 'fast_food' }

      it { is_expected.to eq 'fastfood' }
    end

    context 'when category is :cafe' do
      let(:category) { 'cafe' }

      it { is_expected.to eq 'local_cafe' }
    end

    context 'when category is :bar' do
      let(:category) { 'bar' }

      it { is_expected.to eq 'local_bar' }
    end

    context 'when category is :pub' do
      let(:category) { 'pub' }

      it { is_expected.to eq 'local_bar' }
    end

    context 'when category is :supermarket' do
      let(:category) { 'supermarket' }

      it { is_expected.to eq 'local_grocery_store' }
    end

    context 'when category is :grocery' do
      let(:category) { 'grocery' }

      it { is_expected.to eq 'local_grocery_store' }
    end

    context 'when category is :farm' do
      let(:category) { 'farm' }

      it { is_expected.to eq 'local_grocery_store' }
    end

    context 'when category is :pastry' do
      let(:category) { 'pastry' }

      it { is_expected.to eq 'bakery_dining' }
    end

    context 'when category is :bakery' do
      let(:category) { 'bakery' }

      it { is_expected.to eq 'bakery_dining' }
    end

    context 'when category is :confectionery' do
      let(:category) { 'confectionery' }

      it { is_expected.to eq 'bakery_dining' }
    end

    context 'when category is :florist' do
      let(:category) { 'florist' }

      it { is_expected.to eq 'local_florist' }
    end

    context 'when category is :alcohol' do
      let(:category) { 'alcohol' }

      it { is_expected.to eq 'wine_bar' }
    end

    context 'when category is :wine' do
      let(:category) { 'wine' }

      it { is_expected.to eq 'wine_bar' }
    end

    context 'when category is :veterinary' do
      let(:category) { 'veterinary' }

      it { is_expected.to eq 'pets' }
    end

    context 'when category is :dentist' do
      let(:category) { 'dentist' }

      it { is_expected.to eq 'medical_services' }
    end

    context 'when category is :doctor' do
      let(:category) { 'doctor' }

      it { is_expected.to eq 'medical_services' }
    end

    context 'when category is :optician' do
      let(:category) { 'optician' }

      it { is_expected.to eq 'medical_services' }
    end

    context 'when category is :medical_supply' do
      let(:category) { 'medical_supply' }

      it { is_expected.to eq 'medical_services' }
    end

    context 'when category is :beauty' do
      let(:category) { 'beauty' }

      it { is_expected.to eq 'health_and_safety' }
    end

    context 'when category is :atm' do
      let(:category) { 'atm' }

      it { is_expected.to eq 'atm' }
    end

    context 'when category is :bank' do
      let(:category) { 'bank' }

      it { is_expected.to eq 'currency_exchange' }
    end

    context 'when category is :exchange' do
      let(:category) { 'exchange' }

      it { is_expected.to eq 'currency_exchange' }
    end

    context 'when category is :payment_terminal' do
      let(:category) { 'payment_terminal' }

      it { is_expected.to eq 'currency_exchange' }
    end

    context 'when category is :money_transfer' do
      let(:category) { 'money_transfer' }

      it { is_expected.to eq 'currency_exchange' }
    end

    context 'when category is :hotel' do
      let(:category) { 'hotel' }

      it { is_expected.to eq 'hotel' }
    end

    context 'when category is :guest_house' do
      let(:category) { 'guest_house' }

      it { is_expected.to eq 'hotel' }
    end

    context 'when category is :"bed and breakfast"' do
      let(:category) { 'bed and breakfast' }

      it { is_expected.to eq 'hotel' }
    end

    context 'when category is :motel' do
      let(:category) { 'motel' }

      it { is_expected.to eq 'hotel' }
    end

    context 'when category is :apartment' do
      let(:category) { 'apartment' }

      it { is_expected.to eq 'apartment' }
    end

    context 'when category is :chalet' do
      let(:category) { 'chalet' }

      it { is_expected.to eq 'chalet' }
    end

    context 'when category is :camp_site' do
      let(:category) { 'camp_site' }

      it { is_expected.to eq 'camping' }
    end

    context 'when category is :toys' do
      let(:category) { 'toys' }

      it { is_expected.to eq 'toys' }
    end

    context 'when category is :games' do
      let(:category) { 'games' }

      it { is_expected.to eq 'games' }
    end

    context 'when category is :theme_park' do
      let(:category) { 'theme_park' }

      it { is_expected.to eq 'attractions' }
    end

    context 'when category is :kindergarten' do
      let(:category) { 'kindergarten' }

      it { is_expected.to eq 'child_friendly' }
    end

    context 'when category is :car_repair' do
      let(:category) { 'car_repair' }

      it { is_expected.to eq 'car_repair' }
    end

    context 'when category is :car_parts' do
      let(:category) { 'car_parts' }

      it { is_expected.to eq 'car_repair' }
    end

    context 'when category is :car_rental' do
      let(:category) { 'car_rental' }

      it { is_expected.to eq 'directions_car' }
    end

    context 'when category is :it' do
      let(:category) { 'it' }

      it { is_expected.to eq 'computer' }
    end

    context 'when category is :hardware' do
      let(:category) { 'hardware' }

      it { is_expected.to eq 'computer' }
    end

    context 'when category is :computer' do
      let(:category) { 'computer' }

      it { is_expected.to eq 'computer' }
    end

    context 'when category is :video_games' do
      let(:category) { 'video_games' }

      it { is_expected.to eq 'gamepad' }
    end

    context 'when category is :mobile_phone' do
      let(:category) { 'mobile_phone' }

      it { is_expected.to eq 'local_phone' }
    end

    context 'when category is :telecommunication' do
      let(:category) { 'telecommunication' }

      it { is_expected.to eq 'local_phone' }
    end

    context 'when category is :camera' do
      let(:category) { 'camera' }

      it { is_expected.to eq 'camera' }
    end

    context 'when category is :photo' do
      let(:category) { 'photo' }

      it { is_expected.to eq 'photo' }
    end

    context 'when category is :books' do
      let(:category) { 'books' }

      it { is_expected.to eq 'library_books' }
    end

    context 'when category is :library' do
      let(:category) { 'library' }

      it { is_expected.to eq 'library_books' }
    end

    context 'when category is :dancing_school' do
      let(:category) { 'dancing_school' }

      it { is_expected.to eq 'school' }
    end

    context 'when category is :bag' do
      let(:category) { 'bag' }

      it { is_expected.to eq 'shopping_bag' }
    end

    context 'when category is :bicycle_repair_station' do
      let(:category) { 'bicycle_repair_station' }

      it { is_expected.to eq 'tire_repair' }
    end

    context 'when category is :laundry' do
      let(:category) { 'laundry' }

      it { is_expected.to eq 'local_laundry_service' }
    end

    context 'when category is :garden_centre' do
      let(:category) { 'garden_centre' }

      it { is_expected.to eq 'park' }
    end

    context 'when category is unknown' do
      let(:category) { 'foobar' }

      it { is_expected.to eq 'local_activity' }
    end

    context 'when category is nil' do
      let(:category) { nil }

      it { is_expected.to eq 'local_activity' }
    end

    shared_examples 'a category with icon' do |category, icon|
      it "returns #{icon} for #{category}" do
        expect(described_class.call(category)).to eq icon
      end
    end

    {
      'food_court' => 'restaurant',
      'snack' => 'fastfood',
      'ice_cream' => 'icecream',
      'biergarten' => 'local_bar',
      'nightclub' => 'nightlife',
      'brewery' => 'sports_bar',
      'distillery' => 'liquor',
      'winery' => 'wine_bar',
      'beverages' => 'local_drink',
      'tea' => 'emoji_food_beverage',
      'drinking_water' => 'water_drop',
      'seafood' => 'set_meal',
      'chocolate' => 'bakery_dining',
      'butcher' => 'local_grocery_store',
      'honey' => 'hive',
      'agrarian' => 'agriculture',
      'kiosk' => 'storefront',
      'mall' => 'local_mall',
      'online_store' => 'shopping_cart',
      'vending_machine' => 'local_convenience_store',
      'second_hand' => 'sell',
      'clothes' => 'checkroom',
      'leather' => 'shopping_bag',
      'jewelry' => 'diamond',
      'watchmaker' => 'watch',
      'gift' => 'redeem',
      'party' => 'celebration',
      'hobby' => 'toys',
      'tobacco' => 'smoking_rooms',
      'e-cigarette' => 'vaping_rooms',
      'growshop' => 'grass',
      'esoteric' => 'auto_awesome',
      'construction_company' => 'construction',
      'joiner' => 'carpenter',
      'furniture' => 'chair',
      'bed' => 'bed',
      'bathroom_furnishing' => 'bathtub',
      'appliance' => 'kitchen',
      'lighting' => 'lightbulb',
      'fireplace' => 'fireplace',
      'curtain' => 'curtains',
      'window_blind' => 'blinds',
      'shutter' => 'roller_shades',
      'window_construction' => 'window',
      'doors' => 'door_front',
      'stairs' => 'stairs',
      'fence_maker' => 'fence',
      'roofer' => 'roofing',
      'painter' => 'format_paint',
      'electrician' => 'electrical_services',
      'solar_panels' => 'solar_power',
      'plumber' => 'plumbing',
      'hvac' => 'hvac',
      'gas' => 'propane_tank',
      'locksmith' => 'key',
      'handyman' => 'handyman',
      'tools' => 'hardware',
      'architect' => 'architecture',
      'cleaning' => 'cleaning_services',
      'dry_cleaning' => 'dry_cleaning',
      'pest_control' => 'pest_control',
      'gardener' => 'yard',
      'nature_reserve' => 'park',
      'recycling' => 'recycling',
      'storage_rental' => 'warehouse',
      'orthodontics' => 'medical_services',
      'cardiology' => 'medical_services',
      'hospital' => 'local_hospital',
      'pharmacy' => 'local_pharmacy',
      'laboratory' => 'biotech',
      'vaccination' => 'vaccines',
      'hearing_aids' => 'hearing',
      'midwife' => 'pregnant_woman',
      'psychology' => 'psychology',
      'physiotherapy' => 'accessibility_new',
      'naturopathy' => 'healing',
      'massage' => 'spa',
      'sauna' => 'sauna',
      'nutrition_counselling' => 'monitor_weight',
      'nail_salon' => 'health_and_safety',
      'hairdresser' => 'content_cut',
      'tattoo' => 'brush',
      'animal_shelter' => 'pets',
      'pawnbroker' => 'currency_exchange',
      'bitcoin' => 'currency_bitcoin',
      'accountant' => 'account_balance',
      'lawyer' => 'gavel',
      'estate_agent' => 'real_estate_agent',
      'consulting' => 'business_center',
      'coworking_space' => 'workspaces',
      'marketing' => 'campaign',
      'association' => 'groups',
      'charity' => 'volunteer_activism',
      'private_investigator' => 'security',
      'translator' => 'translate',
      'event_planner' => 'event',
      'trophy' => 'emoji_events',
      'place_of_worship' => 'church',
      'computer_repair' => 'computer',
      'web_design' => 'web',
      'electronics' => 'devices',
      'hifi' => 'speaker',
      'mobile_phone_accessories' => 'local_phone',
      'photographer' => 'photo_camera',
      'audiovisual_production' => 'videocam',
      'video' => 'movie',
      'copyshop' => 'print',
      'signmaker' => 'signpost',
      'publisher' => 'menu_book',
      'newsagent' => 'newspaper',
      'stationery' => 'edit_note',
      'pottery' => 'palette',
      'museum' => 'museum',
      'cinema' => 'theaters',
      'theatre' => 'theater_comedy',
      'luthier' => 'music_note',
      'piano_tuner' => 'piano',
      'university' => 'school',
      'research' => 'science',
      'childcare' => 'child_friendly',
      'escape_game' => 'attractions',
      'lottery' => 'casino',
      'ticket' => 'confirmation_number',
      'travel_agency' => 'travel_explore',
      'tours' => 'tour',
      'sports_centre' => 'sports',
      'crossfit' => 'fitness_center',
      'yoga' => 'self_improvement',
      'karate' => 'sports_martial_arts',
      'futsal' => 'sports_soccer',
      'padel' => 'sports_tennis',
      'miniature_golf' => 'golf_course',
      'softball' => 'sports_baseball',
      'beachvolleyball' => 'sports_volleyball',
      'ice_hockey' => 'sports_hockey',
      'gymnastics' => 'sports_gymnastics',
      'climbing' => 'hiking',
      'running' => 'directions_run',
      'skiing' => 'downhill_skiing',
      'skate_shop' => 'skateboarding',
      'roller_skating' => 'roller_skating',
      'fishing' => 'phishing',
      'swimming_pool' => 'pool',
      'surf' => 'surfing',
      'dive_centre' => 'scuba_diving',
      'canoe' => 'kayaking',
      'marina' => 'sailing',
      'free_flying' => 'paragliding',
      'aerodrome' => 'flight',
      'resort' => 'hotel',
      'caravan_site' => 'camping',
      'shelter' => 'night_shelter',
      'car_service' => 'car_repair',
      'car' => 'directions_car',
      'tyres' => 'tire_repair',
      'car_wash' => 'local_car_wash',
      'charging_station' => 'ev_station',
      'fuel' => 'local_gas_station',
      'parking' => 'local_parking',
      'motorcycle' => 'two_wheeler',
      'bicycle' => 'pedal_bike',
      'taxi' => 'local_taxi',
      'bus_station' => 'directions_bus',
      'transport' => 'commute',
      'courier' => 'local_shipping',
      'post_office' => 'local_post_office',
      'luggage_locker' => 'luggage'
    }.each do |category, icon|
      it_behaves_like 'a category with icon', category, icon
    end
  end

  describe 'CATEGORIES_BY_ICON' do
    let(:spritesheet_icons) do
      Rails.public_path.join('map/spritesheet.svg').read.scan(/<symbol[^>]* id="([^"]+)"/).flatten
    end

    it 'only uses icons of the spritesheet' do
      expect(described_class::CATEGORIES_BY_ICON.keys - spritesheet_icons).to be_empty
    end

    it 'maps each category to a single icon' do
      duplicates = described_class::CATEGORIES_BY_ICON.values.flatten.tally.select { |_, count| count > 1 }

      expect(duplicates.keys).to be_empty
    end

    it 'does not use categories merged by ExtractCategory' do
      categories = described_class::CATEGORIES_BY_ICON.values.flatten

      expect(categories & ExtractCategory::CATEGORIES_BY_ALIAS.keys).to be_empty
    end

    it 'only contains strings', :aggregate_failures do
      expect(described_class::CATEGORIES_BY_ICON.keys).to all(be_a(String))
      expect(described_class::CATEGORIES_BY_ICON.values.flatten).to all(be_a(String))
    end
  end
end
