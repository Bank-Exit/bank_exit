class CommentMailer < ApplicationMailer
  def send_report_comment
    @comment = params[:comment]
    @description = params[:description]

    # A merchant or a directory.
    @commentable = @comment.commentable.decorate

    store_text_copy(comment: @comment, commentable: @commentable, description: @description)

    mail
  end
end
