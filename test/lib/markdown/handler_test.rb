require 'test_helper'

class MarkdownHandlerTest < ActiveSupport::TestCase
  Template = Struct.new(:format, :type, :short_identifier, :virtual_path)

  setup do
    @annotate = ActionView::Base.annotate_rendered_view_with_filenames
    ActionView::Base.annotate_rendered_view_with_filenames = true
  end

  teardown do
    ActionView::Base.annotate_rendered_view_with_filenames = @annotate
  end

  test 'should not annotate the Markdown with the template filename' do
    template = Template.new(:html, nil, 'app/views/blogs/show.html.md', 'blogs/show')

    assert_not_includes Markdown::Handler.call(template, '# Title'), 'BEGIN app/views/blogs/show.html.md'
  end
end
