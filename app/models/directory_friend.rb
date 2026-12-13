class DirectoryFriend
  include ActiveModel::Model
  include ActiveModel::Attributes
  include YamlLoadable

  attribute :name, :string
  attribute :link, :string
  attribute :icon, :string
  attribute :image, :string
  attribute :svg_image, :string
  # Identifier of a project of the Collective, which gives its title and logo.
  attribute :project, :string

  validates :name, presence: true
  validates :link, presence: true

  def self.all
    data = load_yaml('db/yaml/directory_friends.yml')

    data.filter_map do |row|
      model = new(row)
      next unless model.valid?

      DirectoryFriendDecorator.new(model)
    end
  end
end
