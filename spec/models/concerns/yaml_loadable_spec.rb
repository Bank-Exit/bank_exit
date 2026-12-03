require 'rails_helper'

RSpec.describe YamlLoadable do
  let(:model) do
    Class.new do
      include YamlLoadable
    end
  end

  let(:path) { 'db/yaml/contacts.yml' }

  before do
    allow(YAML).to receive(:load_file).and_call_original
  end

  context 'when code reloading is disabled' do
    before do
      allow(Rails.application.config).to receive(:enable_reloading).and_return(false)
      described_class.const_get(:CACHE).delete(path)

      2.times { model.load_yaml(path) }
    end

    it 'parses the file once' do
      expect(YAML).to have_received(:load_file).with(path).once
    end

    it 'returns a copy safe to mutate' do
      model.load_yaml(path).first['title'] = 'Updated'

      expect(model.load_yaml(path).first['title']).not_to eq 'Updated'
    end
  end

  context 'when code reloading is enabled' do
    before do
      allow(Rails.application.config).to receive(:enable_reloading).and_return(true)

      2.times { model.load_yaml(path) }
    end

    it 'parses the file on each call' do
      expect(YAML).to have_received(:load_file).with(path).twice
    end
  end
end
