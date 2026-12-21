class DirectoryMailer < ApplicationMailer
  def send_new_directory
    @directory_id = params[:directory_id]
    @proposition_from = params[:proposition_from]

    store_text_copy(directory_id: @directory_id, proposition_from: @proposition_from)

    mail reply_to: @proposition_from
  end
end
