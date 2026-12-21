class MerchantMailer < ApplicationMailer
  def send_new_merchant
    @data = params[:data]
    @proposition_from = params[:proposition_from]

    store_text_copy(data: @data)

    mail reply_to: @proposition_from
  end

  def send_report_merchant
    @merchant = params[:merchant].decorate
    @description = params[:description]

    store_text_copy(merchant: @merchant, description: @description)

    mail
  end
end
