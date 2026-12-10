require 'test_helper'

class DirectoryBlueprintTest < ActiveSupport::TestCase
  setup do
    @directory = FactoryBot.create(:directory, id: 123_456, name: 'FooBar', description: 'Lorem ipsum !',
                                               category: 'health')
  end

  test 'should render the attributes of a directory' do
    freeze_time

    expected = {
      id: 123_456,
      name: 'FooBar',
      description: 'Lorem ipsum !',
      category: 'health',
      last_survey_on: Time.current.iso8601,
      directory_url: Rails.application.routes.url_helpers.directory_url(@directory),
      coins: [],
      contacts: [],
      delivery_zones: []
    }

    assert_equal expected, render(@directory)
  end

  test 'should render the URL of the logo and of the banner' do
    json = render(FactoryBot.create(:directory, :with_logo, :with_banner))

    assert_includes json.keys, :logo_url
    assert_includes json.keys, :banner_url
  end

  test 'should render the enabled coin wallets of the directory' do
    FactoryBot.create(:coin_wallet, :bitcoin, walletable: @directory)
    FactoryBot.create(:coin_wallet, :monero, walletable: @directory)
    FactoryBot.create(:coin_wallet, :june, walletable: @directory, enabled: false)
    FactoryBot.create(:coin_wallet, :lightning)

    coins = render(@directory)[:coins]

    assert_equal %w[bitcoin monero], coins.pluck(:name)
    assert_equal [String, String], coins.pluck(:public_address).map(&:class)
  end

  test 'should render the enabled contacts of the directory' do
    FactoryBot.create(:contact_way, :website, value: 'https://mywebsite.com', contactable: @directory)
    FactoryBot.create(:contact_way, :email, value: 'myemail@demo.test', contactable: @directory)
    FactoryBot.create(:contact_way, :telegram, value: 'https://t.me/foobar', contactable: @directory)
    FactoryBot.create(:contact_way, :facebook, contactable: @directory, enabled: false)
    FactoryBot.create(:contact_way, :matrix)

    expected = [
      { name: 'website', value: 'https://mywebsite.com' },
      { name: 'email', value: 'myemail@demo.test' },
      { name: 'telegram', value: 'https://t.me/foobar' }
    ]

    assert_equal expected, render(@directory)[:contacts]
  end

  test 'should render the enabled delivery zones of the directory' do
    FactoryBot.create(:delivery_zone, :country_japan, deliverable: @directory)
    FactoryBot.create(:delivery_zone, :world, deliverable: @directory, enabled: false)
    FactoryBot.create(:delivery_zone, :department_77)

    expected = [
      { city_name: nil, continent_code: 'AS', country_code: 'JP', department_code: nil, name: 'country',
        region_code: nil, value: 'JP' }
    ]

    assert_equal expected, render(@directory)[:delivery_zones]
  end

  private

  def render(directory)
    DirectoryBlueprint.render_as_hash(directory)
  end
end
