# Loads the YAML files of the models that are not stored in the database.
#
# Parsed files are cached per path, as they only change on deploy. The
# cache is skipped when code reloading is enabled so that YAML edits are
# picked up in development, like in {Findable}.
module YamlLoadable
  extend ActiveSupport::Concern

  CACHE = Concurrent::Map.new
  private_constant :CACHE

  class_methods do
    # @param path [String] e.g. "db/yaml/contacts.yml"
    # @return [Object] a copy of the parsed data, safe to mutate
    def load_yaml(path)
      return YAML.load_file(path, permitted_classes: [Date]) if Rails.application.config.enable_reloading

      CACHE.compute_if_absent(path) { YAML.load_file(path, permitted_classes: [Date]).freeze }.deep_dup
    end
  end
end
