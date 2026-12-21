class CommentMailer < ApplicationMailer
  def send_report_comment
    @comment = params[:comment]
    @description = params[:description]

    @merchant = @comment.commentable.decorate

    store_text_copy(comment: @comment, merchant: @merchant, description: @description)

    mail
  end
end
