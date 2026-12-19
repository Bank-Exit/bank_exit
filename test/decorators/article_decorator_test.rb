require 'test_helper'

class ArticleDecoratorTest < ActiveSupport::TestCase
  test 'should bind the punctuation of the title, short title and overview to their words' do
    blog = ArticleDecorator.new(Blog.new(title: 'Qubic : faut-il s’inquiéter ?', short_title: 'Qubic : IA',
                                         overview: 'Un « débat »'))

    assert_equal "Qubic\u00A0: faut-il s’inquiéter\u202F?", blog.title
    assert_equal "Qubic\u00A0: IA", blog.short_title
    assert_equal "Un «\u00A0débat\u00A0»", blog.overview
  end
end
