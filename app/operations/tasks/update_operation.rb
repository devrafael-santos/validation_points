module Tasks
  class UpdateOperation < ApplicationOperation
    def initialize(task:, params:)
      @task = task
      @params = params
    end

    def call
      if @task.update(@params)
        TaskMailer.task_completed(@task).deliver_later if @task.stage_production?
        Tasks::UrgentAlertJob.perform_later(@task.id) if @task.saved_change_to_priority? && @task.priority_urgent?
        success(@task)
      else
        failure(@task.errors.full_messages, @task)
      end
    end
  end
end
