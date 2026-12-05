require 'rails_helper'

RSpec.describe AutoLinker do
  describe '.call' do
    subject(:linked) { described_class.call(text, **options) }

    let(:options) { {} }

    context 'with a blank text' do
      let(:text) { nil }

      it { is_expected.to eq '' }
    end

    context 'without URL' do
      let(:text) { '<span class="json-string">"Bakery"</span>' }

      it { is_expected.to eq text }
    end

    context 'with a URL in an HTML text' do
      let(:text) { %(<span class="json-string">"https://example.com/a?b=1&amp;c=2"</span>) }

      it 'links the URL' do
        expect(linked).to eq(
          %(<span class="json-string">"<a href="https://example.com/a?b=1&amp;c=2">https://example.com/a?b=1&amp;c=2</a>"</span>)
        )
      end
    end

    context 'with a www URL' do
      let(:text) { 'Visit www.example.com' }

      it { is_expected.to eq 'Visit <a href="http://www.example.com">www.example.com</a>' }
    end

    context 'with trailing punctuation' do
      let(:text) { 'Visit https://example.com. Or (https://example.org), or https://en.wikipedia.org/wiki/Foo_(bar).' }

      it 'leaves the punctuation out of the links' do
        expect(linked).to eq(
          'Visit <a href="https://example.com">https://example.com</a>. ' \
          'Or (<a href="https://example.org">https://example.org</a>), ' \
          'or <a href="https://en.wikipedia.org/wiki/Foo_(bar)">https://en.wikipedia.org/wiki/Foo_(bar)</a>.'
        )
      end
    end

    context 'with an email address' do
      let(:text) { 'Write to shop@example.com' }

      it { is_expected.to eq 'Write to <a href="mailto:shop@example.com">shop@example.com</a>' }

      context 'when only linking URLs' do
        let(:options) { { link: :urls } }

        it { is_expected.to eq text }
      end
    end

    context 'with an existing link' do
      let(:text) { '<a href="https://example.com">https://example.com</a>' }

      it { is_expected.to eq text }
    end

    context 'with HTML attributes' do
      let(:text) { 'https://example.com' }
      let(:options) { { attributes: { target: :_blank, rel: 'noopener' } } }

      it { is_expected.to eq '<a target="_blank" rel="noopener" href="https://example.com">https://example.com</a>' }
    end

    context 'with HTML characters around the URL' do
      let(:text) { '&lt;b&gt; https://example.com' }

      it { is_expected.to eq '&lt;b&gt; <a href="https://example.com">https://example.com</a>' }
    end

    context 'with unsafe HTML' do
      let(:text) { '<script>alert(1)</script><b onclick="alert(1)">https://example.com</b>' }

      it { is_expected.to eq 'alert(1)<b><a href="https://example.com">https://example.com</a></b>' }
    end

    it { expect(described_class.call('https://example.com')).to be_html_safe }
  end
end
