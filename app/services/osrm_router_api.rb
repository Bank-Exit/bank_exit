class OSRMRouterAPI
  include HTTParty

  # Raised when OSRM does not answer.
  class Error < StandardError; end

  NETWORK_ERRORS = [
    HTTParty::Error, Timeout::Error, SocketError, SystemCallError, OpenSSL::SSL::SSLError
  ].freeze
  private_constant :NETWORK_ERRORS

  base_uri 'https://router.project-osrm.org'
  headers 'User-Agent' => Setting::BANK_EXIT_DEFAULT_USER_AGENT
  # Called while the visitor is waiting.
  default_timeout 10

  # @raise [Error]
  def calculate_itinerary(dep_lat, dep_long, arr_lat, arr_long, detailed_steps: false)
    coordinates = "#{dep_long},#{dep_lat};#{arr_long},#{arr_lat}"

    self.class.get("/route/v1/driving/#{coordinates}", query: {
                     overview: :full,
                     steps: detailed_steps,
                     alternatives: false
                   })
  rescue *NETWORK_ERRORS => e
    raise Error, "OSRM error: #{e.message}"
  end
end
