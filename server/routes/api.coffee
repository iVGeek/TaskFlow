express = require 'express'
router = express.Router()

Task = require '../models/task'
User = require '../models/user'

# Task CRUD operations
class TaskAPI
  constructor: ->
    router.get '/tasks', @getTasks
    router.get '/tasks/:id', @getTask
    router.post '/tasks', @createTask
    router.put '/tasks/:id', @updateTask
    router.delete '/tasks/:id', @deleteTask
    router.get '/tasks/status/:status', @getTasksByStatus

  getTasks: (req, res, next) =>
    try
      page = parseInt(req.query.page) or 1
      limit = parseInt(req.query.limit) or 10
      skip = (page - 1) * limit
      
      query = {}
      query.status = req.query.status if req.query.status
      query.priority = req.query.priority if req.query.priority
      
      if req.query.tags
        query.tags = $in: req.query.tags.split ','
      
      tasksPromise = Task.find(query)
        .populate('assignedTo', 'username email')
        .populate('createdBy', 'username email')
        .sort(createdAt: -1)
        .skip(skip)
        .limit(limit)
        .exec()
      
      countPromise = Task.countDocuments(query).exec()
      
      [tasks, total] = await Promise.all [tasksPromise, countPromise]
      
      res.json
        tasks: tasks
        pagination:
          page: page
          limit: limit
          total: total
          pages: Math.ceil(total / limit)
    
    catch error
      next error

  getTask: (req, res, next) =>
    try
      task = await Task.findById(req.params.id)
        .populate('assignedTo', 'username email')
        .populate('createdBy', 'username email')
      
      return res.status(404).json(error: 'Task not found') unless task
      
      res.json task
    catch error
      next error

  createTask: (req, res, next) =>
    try
      taskData = req.body
      taskData.createdBy = req.user?.id or 'system' # In real app, from auth middleware
      
      task = new Task taskData
      await task.save()
      
      await task.populate('assignedTo createdBy', 'username email').execPopulate()
      
      res.status(201).json task
    catch error
      next error

  updateTask: (req, res, next) =>
    try
      task = await Task.findByIdAndUpdate(
        req.params.id,
        req.body,
        new: true,
        runValidators: true
      ).populate('assignedTo createdBy', 'username email')
      
      return res.status(404).json(error: 'Task not found') unless task
      
      res.json task
    catch error
      next error

  deleteTask: (req, res, next) =>
    try
      task = await Task.findByIdAndDelete req.params.id
      return res.status(404).json(error: 'Task not found') unless task
      
      res.json message: 'Task deleted successfully'
    catch error
      next error

  getTasksByStatus: (req, res, next) =>
    try
      tasks = await Task.findByStatus req.params.status
      res.json tasks
    catch error
      next error

# Initialize routes
new TaskAPI()

module.exports = router
