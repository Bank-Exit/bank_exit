require 'webmock/minitest'

WebMock.disable_net_connect!(allow_localhost: true)

# Stubs the external APIs called by the pages.
module WebMockTestHelper
  # Last tag of the repository, shown in the "About" modal.
  def stub_github_tags
    stub_request(:get, %r{\Ahttps://api\.github\.com/repos/.+/tags\z})
      .to_return_json(status: 200, body: [{ name: 'v1.1.1', commit: { sha: 'abcdef123456' } }])
  end
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include WebMockTestHelper

  setup :stub_github_tags
end
