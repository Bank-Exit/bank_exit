# Reads the features enabled in the admin, see {Setting::FEATURES}. Not
# available while the application boots, as it needs the database.
module FeatureFlag
  module_function

  def enabled?(key)
    Setting.current.public_send(:"#{key}_enabled?")
  end

  def disabled?(key)
    !enabled?(key)
  end
end
