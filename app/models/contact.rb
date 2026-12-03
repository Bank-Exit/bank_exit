# This class acts as a model (not related to the database)
# to interact more elegantly with the contact ways.
class Contact
  include ActiveModel::Model
  include ActiveModel::Attributes
  include YamlLoadable

  attribute :identifier, :string
  attribute :title, :string
  attribute :icon, :string
  attribute :public_key, :string
  attribute :sticker, :string
  attribute :pgp_key, :string
  attribute :pgp_key_fingerprint, :string
  attribute :color_hex, :string

  attr_accessor :links

  def self.all
    data = load_yaml('db/yaml/contacts.yml')

    data.map { |row| new(row).decorate }
  end

  def decorate
    ContactDecorator.new(self)
  end
end
