module ModalsHelper
  def render_modal(**, &)
    render('application/modal', **, modal_body_html: capture(&))
  end
end
