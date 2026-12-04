class Tasks::CreateOperation < ApplicationOperation
  def initialize(params:)
    @params = params
  end

  def call
    task = Task.new(@params)
    if task.save
      Tasks::UrgentAlertJob.perform_later(task.id) if task.priority_urgent?
      success(task)
    else
      failure(task.errors.full_messages, task)
    end
  end
end
