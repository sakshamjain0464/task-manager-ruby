module TasksHelper
  def task_status_label(status)
    status.to_s.humanize
  end

  def task_status_class(status)
    "status-badge status-badge--#{status.to_s.dasherize}"
  end

  def task_status_options
    Task::STATUSES.map { |status| [task_status_label(status), status] }
  end

  def task_due_badge(task)
    case task_due_state(task)
    when :overdue
      "Overdue"
    when :today
      "Due today"
    when :soon
      "Due soon"
    end
  end

  def task_due_badge_class(task)
    case task_due_state(task)
    when :overdue
      "due-badge due-badge--overdue"
    when :today
      "due-badge due-badge--today"
    when :soon
      "due-badge due-badge--soon"
    end
  end

  def task_due_date_text(task)
    return "No deadline set" unless task.due_date.present?

    task.due_date.strftime("%b %-d, %Y at %-I:%M %p")
  end

  private

  def task_due_state(task)
    return unless task.due_date.present?

    return :overdue if task.due_date < Time.current && task.status != "completed"
    return :today if task.due_date.to_date == Date.current
    return :soon if task.due_date <= 3.days.from_now && task.status != "completed"
  end
end
