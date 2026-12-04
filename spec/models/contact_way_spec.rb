require 'rails_helper'

RSpec.describe ContactWay do
  it { is_expected.to define_enum_for(:role).with_values(described_class.roles.keys) }

  context 'when role is :email' do
    subject { build_stubbed :contact_way, :email }

    it { is_expected.to allow_value('foobar@test.com').for(:value) }
    it { is_expected.not_to allow_values(nil, 'foobar', 'https://foobar.com').for(:value) }
  end

  context 'when role is :website' do
    subject { build_stubbed :contact_way, :website }

    it { is_expected.to allow_value('https://foobar.com', 'http://foobar.com', 'foobar.com', 'foobar.com/index.html', 'foobar.finance').for(:value) }
    it { is_expected.not_to allow_values(nil, 'foobar', 'foobar@test.com').for(:value) }
  end

  context 'when role is :simplex' do
    subject { build_stubbed :contact_way, :simplex }

    it { is_expected.to allow_values('123456', 'https://simplex.chat/123456').for(:value) }
  end

  # Roles whose value is not turned into an URL by {SocialUrlPrefixer}.
  %i[substack nostr simplex].each do |role|
    context "when role is :#{role}" do
      subject(:contact_way) { build :contact_way, role }

      it { is_expected.to allow_values('foobar', 'https://foobar.com', 'http://foobar.com').for(:value) }

      it do
        expect(contact_way).not_to allow_values(
          'javascript:alert(1)', 'JavaScript:alert(1)', " \tjavascript:alert(1)",
          "java\tscript:alert(1)", "java\nscript:alert(1)",
          'data:text/html,<script>alert(1)</script>', 'vbscript:msgbox(1)'
        ).for(:value)
      end
    end
  end

  describe '#safe_link?' do
    subject { build(:contact_way, value: value).safe_link? }

    context 'with an https URL' do
      let(:value) { 'https://foobar.com' }

      it { is_expected.to be true }
    end

    context 'with an xmpp URL' do
      let(:value) { 'xmpp:foo@bar.com' }

      it { is_expected.to be true }
    end

    context 'with a handle' do
      let(:value) { '@foobar' }

      it { is_expected.to be true }
    end

    context 'with a javascript URL' do
      let(:value) { "\u0000 java\tscript:alert(1)" }

      it { is_expected.to be false }
    end
  end
end
