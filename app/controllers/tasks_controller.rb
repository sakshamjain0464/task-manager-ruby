class TasksController < ApplicationController
  before_action :authenticate_user!
  before_action :set_task, only: %i[show edit update destroy]

  def index
    @tasks = current_user.tasks.order(:due_date, created_at: :desc).to_a
    @task_groups = Task::STATUSES.index_with do |status|
      @tasks.select { |task| task.status == status }
    end
    @task_counts = @task_groups.transform_values(&:size)
    @featured_task = @task_groups["in_progress"].first || next_up_task || @tasks.first
    @due_soon_count = @tasks.count do |task|
      task.due_date.present? && task.due_date.between?(Time.current, 3.days.from_now) && task.status != "completed"
    end
    @overdue_count = @tasks.count do |task|
      task.due_date.present? && task.due_date < Time.current && task.status != "completed"
    end
    @completion_rate = @tasks.empty? ? 0 : ((@task_counts["completed"].to_f / @tasks.size) * 100).round
  end

  def show; end

  def new
    @task = current_user.tasks.new(
      status: "pending",
      due_date: 2.days.from_now.change(hour: 10, min: 0)
    )
  end

  def create
    @task = current_user.tasks.new(task_params)

    if @task.save
      redirect_to task_path(@task), notice: "Task created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @task.update(task_params)
      redirect_to task_path(@task), notice: "Task updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @task.destroy
    redirect_to tasks_path, notice: "Task removed from your workspace."
  end

  private

  def set_task
    @task = current_user.tasks.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :status, :due_date)
  end

  def next_up_task
    @tasks.find do |task|
      task.due_date.present? && task.due_date >= Time.current && task.status != "completed"
    end
  end
end
