require 'test_helper'
require 'rake'

class RakeTaskJobTest < ActiveSupport::TestCase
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
