class TaskForm
  constructor: (@app) ->
    @modal = document.getElementById('taskModal')
    @form = document.getElementById('taskForm')
    @isEditing = false
    @currentTaskId = null
    @bindEvents()

  bindEvents: ->
    document.getElementById('newTaskBtn')?.addEventListener 'click', =>
      @openForCreate()
    
    document.getElementById('closeModal')?.addEventListener 'click', =>
      @close()
    
    @form.addEventListener 'submit', (e) =>
      e.preventDefault()
      @submit()

  openForCreate: ->
    @isEditing = false
    @currentTaskId = null
    @form.reset()
    document.getElementById('modalTitle').textContent = 'Create New Task'
    @modal.classList.add 'active'

  openForEdit: (taskId) ->
    task = @app.tasks.find (t) -> t.id is taskId
    return unless task
    
    @isEditing = true
    @currentTaskId = taskId
    document.getElementById('modalTitle').textContent = 'Edit Task'
    
    # Populate form fields
    @form.querySelector('#taskTitle').value = task.title
    @form.querySelector('#taskDescription').value = task.description or ''
    @form.querySelector('#taskPriority').value = task.priority
    @form.querySelector('#taskStatus').value = task.status
    @form.querySelector('#taskDueDate').value = if task.dueDate then new Date(task.dueDate).toISOString().split('T')[0] else ''
    @form.querySelector('#taskEstimatedHours').value = task.estimatedHours or ''
    @form.querySelector('#taskTags').value = task.tags?.join(', ') or ''
    
    @modal.classList.add 'active'

  close: ->
    @modal.classList.remove 'active'
    @form.reset()

  submit: ->
    formData = new FormData(@form)
    taskData = 
      title: formData.get 'title'
      description: formData.get 'description'
      priority: formData.get 'priority'
      status: formData.get 'status'
      dueDate: if formData.get('dueDate') then new Date(formData.get('dueDate')) else null
      estimatedHours: parseInt(formData.get('estimatedHours')) or null
      tags: formData.get('tags')?.split(',').map((tag) -> tag.trim()).filter((tag) -> tag) or []
    
    if @isEditing
      @app.updateTask(@currentTaskId, taskData)
    else
      @app.createTask(taskData)
    
    @close()

module.exports = TaskForm
