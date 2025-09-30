class TaskAPI
  constructor: ->
    @baseURL = '/api'
    @headers = 
      'Content-Type': 'application/json'
      'Accept': 'application/json'

  request: (endpoint, options = {}) ->
    url = "#{@baseURL}#{endpoint}"
    config = 
      method: options.method or 'GET'
      headers: { ...@headers, ...options.headers }
    
    config.body = JSON.stringify(options.body) if options.body
    
    try
      response = await fetch url, config
      
      unless response.ok
        throw new Error "HTTP error! status: #{response.status}"
      
      data = await response.json()
      data
    catch error
      throw new Error "API request failed: #{error.message}"

  getTasks: (params = {}) ->
    queryString = new URLSearchParams(params).toString()
    endpoint = if queryString then "/tasks?#{queryString}" else '/tasks'
    @request endpoint

  getTask: (id) ->
    @request "/tasks/#{id}"

  createTask: (taskData) ->
    @request '/tasks',
      method: 'POST'
      body: taskData

  updateTask: (id, updates) ->
    @request "/tasks/#{id}",
      method: 'PUT'
      body: updates

  deleteTask: (id) ->
    @request "/tasks/#{id}",
      method: 'DELETE'

module.exports = TaskAPI
