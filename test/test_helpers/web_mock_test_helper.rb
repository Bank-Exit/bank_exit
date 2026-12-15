require 'webmock/minitest'

WebMock.disable_net_connect!(allow_localhost: true)

# Stubs the external APIs called by the pages.
module WebMockTestHelper
  # Last tag of the repository, shown in the "About" modal.
  def stub_github_tags
    stub_request(:get, %r{\Ahttps://api\.github\.com/repos/.+/tags\z})
      .to_return_json(status: 200, body: [{ name: 'v1.1.1', commit: { sha: 'abcdef123456' } }])
  end

  # Route to Bourg-La-Reine (92), computed by OSRM.
  def stub_osrm_success
    stub_request(:get, %r{router\.project-osrm\.org/route/v1/driving}).to_return_json(
      status: 200,
      body: {
        routes: [
          {
            distance: 5000,
            duration: 600,
            legs: [],
            geometry: 'civhHmlcMQzAE^CRADCPqBq@UGe@Qu@WOEOGeBi@SGa@MCAGC_@MWIa@MUIc@Mq@Q_Bc@QGKC[GIC' \
                      '[GIAOEBK@KLgARcAx@sD' \
                      'Ps@Ns@DSBKPs@Ns@^qBDO@GJ_@DMHm@PcAJg@D]Ls@DQ??'
          }
        ],
        waypoints: [{ name: 'Bourg-La-Reine' }],
        code: 'Ok'
      }
    )
  end

  def stub_osrm_failure
    stub_request(:get, %r{router\.project-osrm\.org/route/v1/driving})
      .to_return_json(status: 400, body: { code: 'InvalidQuery', message: 'Invalid coordinates' })
  end
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include WebMockTestHelper

  setup :stub_github_tags
end
