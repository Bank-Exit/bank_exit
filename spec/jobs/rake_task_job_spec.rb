require 'rails_helper'
require 'rake'

RSpec.describe RakeTaskJob do
  describe '#perform' do
    subject(:perform) { described_class.perform_now('dummy:count') }

    let(:runs) { [] }

    before do
      allow(Rails.application).to receive(:load_tasks)
      Rake::Task.define_task('dummy:count') { runs << :run }
    end

    after { Rake::Task['dummy:count'].clear }

    it 'runs the task on each call of the same process' do
      2.times { described_class.perform_now('dummy:count') }

      expect(runs).to eq %i[run run]
    end

    it 'does not load the tasks again when the task is defined' do
      perform

      expect(Rails.application).not_to have_received(:load_tasks)
    end
  end
end
