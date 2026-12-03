# This class acts as a model (not related to the database)
# to interact more elegantly with local groups data.
class LocalGroup
  include ActiveModel::Model
  include YamlLoadable

  attr_accessor :name, :link, :countries

  def self.all
    data = load_yaml('db/yaml/local_groups.yml')

    data.map { |row| new(row) }
  end

  def france_count
    countries.find { it['name'] == 'France' }['regions'].count
  end
end
