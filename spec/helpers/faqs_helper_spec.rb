require 'rails_helper'

RSpec.describe FAQsHelper do
  describe '#parsed_faq_answer' do
    subject(:parsed_answer) { parsed_faq_answer(answer) }

    context 'without route' do
      let(:answer) { 'No link here.' }

      it { is_expected.to eq 'No link here.' }
    end

    context 'with a route' do
      let(:answer) { 'See {{maps#index}}.' }

      it 'replaces the route by a link labelled with its URL' do
        url = url_for(controller: 'maps', action: 'index')

        expect(parsed_answer).to eq %(See <a href="#{url}">#{url}</a>.)
      end
    end

    context 'with a tutorial route' do
      let(:answer) { '{{tutorials#show->accounting}}' }

      it 'labels the link with the tutorial title' do
        expect(parsed_answer).to include(">#{ERB::Util.html_escape(Tutorial.find('accounting').title)}</a>")
      end
    end

    context 'with several routes' do
      let(:answer) { '{{maps#index}} and {{maps#index}}' }

      it 'replaces each of them' do
        expect(parsed_answer.scan('<a ').size).to eq 2
      end
    end

    it 'does not modify the given answer' do
      answer = +'See {{maps#index}}.'

      expect { parsed_faq_answer(answer) }.not_to(change { answer })
    end
  end
end
