# Rake is only loaded by the `rake` and `rails` commands, not by the workers.
require 'rake'

# TODO: Delete me once SolidQueue add support for tasks.
# SolidQueue does not handle out of the box calling
# rake tasks. This placeholder jobs allows to patch
# it passing as argument the task to execute.
# @see https://github.com/rails/solid_queue/issues/379#issuecomment-2774496978
class RakeTaskJob < ApplicationJob
  queue_as :default

  def perform(task_name)
    # Loading the tasks again would append their actions a second time.
    Rails.application.load_tasks unless Rake::Task.task_defined?(task_name)

    task = Rake::Task[task_name]
    # A task only runs once per process: re-enable it with its
    # prerequisites, as the worker process runs it on each schedule.
    [task, *task.all_prerequisite_tasks].each(&:reenable)
    task.invoke
  end
end
