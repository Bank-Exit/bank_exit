class MerchantMailerPreview < ActionMailer::Preview
  def send_new_merchant
    merchant_proposal = MerchantProposal.new(
      name: 'Carla Wolfe',
      category: 'jewelry',
      # category: 'other',
      # other_category: 'Foobar',
      street: '1 Odit sint',
      postcode: '12345',
      city: 'Foobar',
      country: 'CH',
      latitude: '46.232192999999995',
      longitude: '2.209666999999996',
      description: "Eos est harum archit\nMy second line",
      coins: MerchantProposal::ALLOWED_COINS,
      website: 'https://mywebsite.com',
      phone: '0102030405',
      contact_session: 'https://example.com/session',
      contact_signal: 'https://example.com/signal',
      contact_matrix: 'https://example.com/matrix',
      contact_jabber: 'https://example.com/jabber',
      contact_telegram: 'https://example.com/telegram',
      contact_facebook: 'https://example.com/facebook',
      contact_instagram: 'https://example.com/instagram',
      contact_twitter: 'https://example.com/twitter',
      contact_youtube: 'https://example.com/youtube',
      contact_tiktok: 'https://example.com/tiktok',
      contact_linkedin: 'https://example.com/linkedin',
      contact_tripadvisor: 'https://example.com/tripadvisor',
      delivery: '1',
      delivery_zone: 'Consequatur sunt se',
      last_survey_on: '1993-03-16',
      nickname: 'Bot',
      ask_kyc: '1',
      proposition_from: 'johndoe@example.com'
    )

    MerchantMailer
      .with(
        data: merchant_proposal.to_osm,
        proposition_from: 'johndoe@example.com'
      )
      .send_new_merchant
  end

  def send_report_merchant
    @merchant = Merchant.take(5).sample
    @description = 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. ' \
                   'Suspendisse ut mauris ultricies tellus cursus commodo. ' \
                   'Vestibulum condimentum turpis ac justo consectetur, et posuere quam commodo. ' \
                   'Nullam nulla enim, hendrerit nec quam eget, volutpat condimentum nibh.'

    MerchantMailer
      .with(merchant: @merchant, description: @description)
      .send_report_merchant
  end
end
