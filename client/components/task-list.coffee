class TaskList
  constructor: (@app) ->
    @container = document.getElementById('taskList')
    @templates = @initializeTemplates()

  initializeTemplates: ->
    taskTemplate: """
      <div class="task-card" data-task-id="{{id}}">
        <div class="task-header">
          <h3 class="task-title">{{title}}</h3>
          <span class="task-priority {{priority}}">{{priority}}</span>
        </div>
        <div class="task-body">
          <p class="task-description">{{description}}</p>
          <div class="task-meta">
            {{#if dueDate}}<span class="due-date">{{formatDate dueDate}}</span>{{/if}}
            {{#if estimatedHours}}<span class="estimated-hours">{{estimatedHours}}h</span>{{/if}}
          </div>
          <div class="task-tags">
            {{#each tags}}<span class="tag">{{this}}</span>{{/each}}
          </div>
        </div>
        <div class="task-actions">
          <button class="btn-complete" data-action="complete">Complete</button>
          <button class="btn-edit" data-action="edit">Edit</button>
          <button class="btn-delete" data-action="delete">Delete</button>
        </div>
      </div>
    """

  render: (tasks) ->
    return @container.innerHTML = '<p class="no-tasks">No tasks found</p>' unless tasks.length
    
    html = tasks.map((task) => @renderTask(task)).join('')
    @container.innerHTML = html
    @bindTaskEvents()

  renderTask: (task) ->
    html = @templates.taskTemplate
      .replace(/{{id}}/g, task.id)
      .replace('{{title}}', @escapeHtml(task.title))
      .replace('{{description}}', @escapeHtml(task.description or ''))
      .replace('{{priority}}', task.priority)
      .replace('{{formatDate dueDate}}', if task.dueDate then new Date(task.dueDate).toLocaleDateString() else '')
      .replace('{{estimatedHours}}', task.estimatedHours or '')
      .replace("{{#each tags}}", if task.tags then task.tags.map((tag) => "<span class='tag'>#{@escapeHtml(tag)}</span>").join('') else '')
    
    # Remove template conditional blocks
    html = html.replace(/{{#if [^}]+}}/g, '').replace(/{{\/if}}/g, '')
    html = html.replace(/{{#each [^}]+}}/g, '').replace(/{{\/each}}/g, '')
    
    html

  bindTaskEvents: ->
    @container.querySelectorAll('.task-actions button').forEach (button) =>
      button.addEventListener 'click', (e) =>
        taskCard = e.target.closest('.task-card')
        taskId = taskCard.dataset.taskId
        action = e.target.dataset.action
        
        @handleTaskAction(taskId, action)

  handleTaskAction: (taskId, action) ->
    switch action
      when 'complete'
        @app.updateTask(taskId, status: 'completed')
      when 'edit'
        @app.taskForm.openForEdit(taskId)
      when 'delete'
        if confirm('Are you sure you want to delete this task?')
          @app.deleteTask(taskId)

  escapeHtml: (text) ->
    div = document.createElement 'div'
    div.textContent = text
    div.innerHTML

module.exports = TaskList
