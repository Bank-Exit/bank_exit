require 'test_helper'
require 'rake'

class RakeTaskJobTest < ActiveSupport::TestCase
  test 'should run the task on each call of the same process' do
    runs = []
    Rake::Task.define_task('dummy:count') { runs << :run }

    2.times { RakeTaskJob.perform_now('dummy:count') }

    assert_equal %i[run run], runs
  ensure
    Rake::Task['dummy:count'].clear
  end

  test 'should not load the tasks again when the task is defined' do
    Rake::Task.define_task('dummy:count')
    loads = 0

    stub_method(Rails.application, :load_tasks, ->(*) { loads += 1 }) do
      RakeTaskJob.perform_now('dummy:count')
    end

    assert_equal 0, loads
  ensure
    Rake::Task['dummy:count'].clear
  end

  # Same structure as `sitemap:refresh:no_ping`, which has no action itself.
  test 'should run the prerequisites on each call of the same process' do
    runs = []
    Rake::Task.define_task('dummy:create') { runs << :run }
    Rake::Task.define_task('dummy:refresh' => 'dummy:create')

    2.times { RakeTaskJob.perform_now('dummy:refresh') }

    assert_equal %i[run run], runs
  ensure
    Rake::Task['dummy:refresh'].clear
    Rake::Task['dummy:create'].clear
  end
end
