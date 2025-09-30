mongoose = require 'mongoose'

priorityLevels = ['low', 'medium', 'high', 'critical']
statusTypes = ['pending', 'in-progress', 'completed', 'cancelled']

taskSchema = new mongoose.Schema
  title:
    type: String
    required: true
    trim: true
    maxlength: 200
  
  description:
    type: String
    trim: true
    maxlength: 1000
  
  priority:
    type: String
    enum: priorityLevels
    default: 'medium'
  
  status:
    type: String
    enum: statusTypes
    default: 'pending'
  
  dueDate: Date
  
  tags: [
    type: String
    trim: true
  ]
  
  estimatedHours:
    type: Number
    min: 0
    max: 1000
  
  actualHours:
    type: Number
    min: 0
    max: 1000
  
  assignedTo:
    type: mongoose.Schema.Types.ObjectId
    ref: 'User'
  
  createdBy:
    type: mongoose.Schema.Types.ObjectId
    ref: 'User'
    required: true
  
  createdAt:
    type: Date
    default: Date.now
  
  updatedAt:
    type: Date
    default: Date.now

# Update updatedAt timestamp before saving
taskSchema.pre 'save', (next) ->
  @updatedAt = Date.now()
  next()

# Index for better query performance
taskSchema.index status: 1, priority: -1
taskSchema.index dueDate: 1
taskSchema.index 'tags': 1

# Static method to get tasks by status
taskSchema.statics.findByStatus = (status) ->
  @find status: status

# Instance method to mark as complete
taskSchema.methods.markComplete = (actualHours) ->
  @status = 'completed'
  @actualHours = actualHours if actualHours?
  @save()

module.exports = mongoose.model 'Task', taskSchema
