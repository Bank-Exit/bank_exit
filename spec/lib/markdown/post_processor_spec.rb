require 'rails_helper'

RSpec.describe Markdown::PostProcessor do
  subject(:html) { described_class.call(Nokogiri::HTML::DocumentFragment.parse(input)).to_html }

  describe 'mermaid diagrams' do
    let(:diagram) { "flowchart LR\n    A --> B" }

    shared_examples 'a mermaid diagram' do
      it 'wraps the diagram source in a mermaid container', :aggregate_failures do
        container = Nokogiri::HTML::DocumentFragment.parse(html).at_css('.mermaid-container')

        expect(container['data-controller']).to eq('mermaid')
        expect(container.at_css('[data-mermaid-target="diagram"]').text).to eq(diagram)
        expect(container.at_css('[data-mermaid-target="loader"]')).to be_present
        expect(html).not_to include('<pre')
      end
    end

    context 'when rendered by the installed Commonmarker' do
      let(:input) do
        Commonmarker.to_html("```mermaid\n#{diagram}\n```\n", options: Markdown::Options::VALUE)
      end

      it_behaves_like 'a mermaid diagram'
    end

    context 'when rendered as `<pre><code class="language-mermaid">` (Commonmarker 3)' do
      let(:input) { "<pre><code class=\"language-mermaid\">#{diagram}\n</code></pre>" }

      it_behaves_like 'a mermaid diagram'
    end

    context 'when rendered as `<pre lang="mermaid">` (Commonmarker 2)' do
      let(:input) { "<pre lang=\"mermaid\"><code>#{diagram}\n</code></pre>" }

      it_behaves_like 'a mermaid diagram'
    end

    context 'when the code block is in another language' do
      let(:input) { "<pre><code class=\"language-ruby\">puts 'Hello'\n</code></pre>" }

      it 'keeps the code block' do
        expect(html).to include('<pre><code class="language-ruby">')
      end
    end
  end
end
