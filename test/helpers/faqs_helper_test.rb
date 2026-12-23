require 'test_helper'

class FAQsHelperTest < ActionView::TestCase
  test 'should keep an answer without route' do
    assert_equal 'No link here.', parsed_faq_answer('No link here.')
  end

  test 'should replace a route by a link labelled with its URL' do
    url = url_for(controller: 'maps', action: 'index')

    assert_equal %(See <a href="#{url}">#{url}</a>.), parsed_faq_answer('See {{maps#index}}.')
  end

  test 'should label a tutorial link with the tutorial title' do
    title = ERB::Util.html_escape(Tutorial.find('accounting').title)

    assert_includes parsed_faq_answer('{{tutorials#show->accounting}}'), ">#{title}</a>"
  end

  test 'should prefer the given label' do
    url = url_for(controller: 'tutorials', action: 'show', id: 'accounting')

    assert_equal %(See <a href="#{url}">our spreadsheet</a>.),
                 parsed_faq_answer('See {{tutorials#show->accounting|our spreadsheet}}.')
  end

  test 'should replace each route' do
    assert_equal 2, parsed_faq_answer('{{maps#index}} and {{maps#index}}').scan('<a ').size
  end

  test 'should not modify the given answer' do
    answer = +'See {{maps#index}}.'

    parsed_faq_answer(answer)

    assert_equal 'See {{maps#index}}.', answer
  end
end
