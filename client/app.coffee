class TaskFlowApp
  constructor: ->
    @tasks = []
    @currentFilter = 'all'
    @api = new TaskAPI()
    @initializeComponents()
    @loadTasks()

  initializeComponents: ->
    @taskList = new TaskList(this)
    @taskForm = new TaskForm(this)
    @bindEvents()

  bindEvents: ->
    # Filter buttons
    document.querySelectorAll('[data-filter]').forEach (button) =>
      button.addEventListener 'click', (e) =>
        @currentFilter = e.target.dataset.filter
        @loadTasks()

    # Search functionality
    document.getElementById('searchInput')?.addEventListener 'input', (e) =>
      @searchTasks e.target.value

  loadTasks: ->
    try
      @showLoading()
      data = await @api.getTasks(status: @currentFilter unless @currentFilter is 'all')
      @tasks = data.tasks
      @taskList.render(@tasks)
    catch error
      @showError "Failed to load tasks: #{error.message}"
    finally
      @hideLoading()

  searchTasks: (query) ->
    return @loadTasks() if query.length < 2
    
    filtered = @tasks.filter (task) ->
      task.title.toLowerCase().includes(query.toLowerCase()) or
      task.description?.toLowerCase().includes(query.toLowerCase()) or
      task.tags?.some((tag) -> tag.toLowerCase().includes(query.toLowerCase()))
    
    @taskList.render(filtered)

  createTask: (taskData) ->
    try
      task = await @api.createTask(taskData)
      @tasks.unshift(task)
      @taskList.render(@tasks)
      @showSuccess 'Task created successfully!'
    catch error
      @showError "Failed to create task: #{error.message}"

  updateTask: (taskId, updates) ->
    try
      task = await @api.updateTask(taskId, updates)
      index = @tasks.findIndex (t) -> t.id is taskId
      @tasks[index] = task if index > -1
      @taskList.render(@tasks)
      @showSuccess 'Task updated successfully!'
    catch error
      @showError "Failed to update task: #{error.message}"

  deleteTask: (taskId) ->
    try
      await @api.deleteTask(taskId)
      @tasks = @tasks.filter (task) -> task.id isnt taskId
      @taskList.render(@tasks)
      @showSuccess 'Task deleted successfully!'
    catch error
      @showError "Failed to delete task: #{error.message}"

  showLoading: ->
    document.getElementById('loading')?.classList.remove 'hidden'

  hideLoading: ->
    document.getElementById('loading')?.classList.add 'hidden'

  showError: (message) ->
    @showNotification message, 'error'

  showSuccess: (message) ->
    @showNotification message, 'success'

  showNotification: (message, type) ->
    notification = document.createElement 'div'
    notification.className = "notification #{type}"
    notification.textContent = message
    
    document.body.appendChild notification
    
    setTimeout ->
      notification.remove()
    , 5000

# Start the application when DOM is loaded
document.addEventListener 'DOMContentLoaded', ->
  window.taskFlowApp = new TaskFlowApp()
