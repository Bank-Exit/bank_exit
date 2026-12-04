require 'rails_helper'

RSpec.describe AnnouncementsHelper do
  describe '#announcement_external_link?' do
    subject { helper.announcement_external_link?(url) }

    context 'with an external URL' do
      let(:url) { 'https://example.test/page' }

      it { is_expected.to be true }
    end

    context 'with an external URL in uppercase' do
      let(:url) { 'HTTP://EXAMPLE.TEST' }

      it { is_expected.to be true }
    end

    context 'with a bank-exit.org URL' do
      let(:url) { 'https://bank-exit.org/fr/maps' }

      it { is_expected.to be false }
    end

    context 'with a relative path' do
      let(:url) { '/fr/maps' }

      it { is_expected.to be false }
    end
  end
end
