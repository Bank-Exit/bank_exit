require 'test_helper'

class MarkdownPostProcessorTest < ActiveSupport::TestCase
  test 'should open the external links in a new tab' do
    link = process_link('https://getsession.org/android')

    assert_equal '_blank', link['target']
    assert_equal 'noopener noreferrer', link['rel']
  end

  test 'should open the internal links in the same tab' do
    [
      '/en/tutorials/session-messaging',
      '#installer-session',
      "http://#{Rails.application.routes.default_url_options[:host]}/en/maps",
      'mailto:contact@example.test'
    ].each do |href|
      link = process_link(href)

      assert_nil link['target'], href
      assert_nil link['rel'], href
    end
  end

  test 'should keep a link with an invalid URL in the same tab' do
    assert_nil process_link('https://exa mple.com')['target']
  end

  private

  def process_link(href)
    fragment = Nokogiri::HTML::DocumentFragment.parse(%(<p><a href="#{href}">Link</a></p>))

    Markdown::PostProcessor.call(fragment).at_css('a')
  end
end
