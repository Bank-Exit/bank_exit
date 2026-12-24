class GithubAPI
  include HTTParty

  # Raised when GitHub answers with an error status, or does not answer.
  class Error < StandardError; end

  NETWORK_ERRORS = [
    HTTParty::Error, Timeout::Error, SocketError, SystemCallError, OpenSSL::SSL::SSLError
  ].freeze
  private_constant :NETWORK_ERRORS

  base_uri 'https://api.github.com'
  # Called while the visitor is waiting.
  default_timeout 10

  def create_issue!(title:, body: nil, labels: [])
    post_body = { title: title }
    post_body[:body] = body if body
    post_body[:labels] = labels if labels

    response = request(:post, 'issues', body: post_body.to_json)

    return response if response.success?

    raise Error, "Github API error: #{response['message']}"
  end

  def update_issue!(id, title: nil, body: nil, labels: [])
    post_body = {}
    post_body[:title] = title if title
    post_body[:body] = body if body
    post_body[:labels] = labels if labels.present?

    response = request(:patch, "issues/#{id}", body: post_body.to_json)

    return response if response.success?

    raise Error, "Github API error: #{response['message']}"
  end

  def get_last_tag!
    Rails.cache.fetch(:github_last_tag, expires_in: 1.day) do
      response = request(:get, 'tags')

      raise Error, "[Github API error] #{response['message']}" unless response.success?

      response.parsed_response
    end
  end

  private

  # @param path [String] relative to the repository
  # @raise [Error] when GitHub does not answer
  def request(http_method, path, **)
    self.class.public_send(http_method, "/repos/#{owner}/#{repo}/#{path}", headers: headers, **)
  rescue *NETWORK_ERRORS => e
    raise Error, "Github API error: #{e.message}"
  end

  def owner
    ENV.fetch('GITHUB_ORGANIZATION', nil)
  end

  def repo
    ENV.fetch('GITHUB_REPOSITORY', nil)
  end

  def token
    ENV.fetch('GITHUB_AUTHENTICATION_TOKEN', nil)
  end

  def headers
    {
      'User-Agent': repo,
      Accept: 'application/vnd.github+json',
      'X-GitHub-Api-Version': '2022-11-28',
      Authorization: "Bearer #{token}"
    }
  end
end
