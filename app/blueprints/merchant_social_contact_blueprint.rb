class MerchantSocialContactBlueprint < Blueprinter::Base
  Merchant::SOCIAL_NETWORKS.each do |network|
    field :"contact_#{network}", name: network, exclude_if_nil: true
  end
end
