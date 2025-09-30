mongoose = require 'mongoose'
bcrypt = require 'bcryptjs'

userSchema = new mongoose.Schema
  username:
    type: String
    required: true
    unique: true
    trim: true
    minlength: 3
    maxlength: 30
  
  email:
    type: String
    required: true
    unique: true
    trim: true
    lowercase: true
  
  password:
    type: String
    required: true
    minlength: 6
  
  preferences:
    theme: 
      type: String
      default: 'light'
    notifications:
      type: Boolean
      default: true
  
  createdAt:
    type: Date
    default: Date.now

# Hash password before saving
userSchema.pre 'save', (next) ->
  return next() unless @isModified 'password'
  
  try
    salt = bcrypt.genSaltSync 10
    @password = bcrypt.hashSync @password, salt
    next()
  catch error
    next error

# Method to check password
userSchema.methods.comparePassword = (candidatePassword) ->
  bcrypt.compareSync candidatePassword, @password

# Virtual for user's full profile (computed property)
userSchema.virtual('profile').get ->
  username: @username
  email: @email
  preferences: @preferences
  createdAt: @createdAt

module.exports = mongoose.model 'User', userSchema
