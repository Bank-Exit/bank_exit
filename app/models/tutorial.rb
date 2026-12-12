class Tutorial < Article
  include Illustrated

  attribute :coins, array: true, default: -> { [] }
end
