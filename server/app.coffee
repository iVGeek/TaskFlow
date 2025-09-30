express = require 'express'
mongoose = require 'mongoose'
cors = require 'cors'
helmet = require 'helmet'
morgan = require 'morgan'

config = require './config/database'
apiRoutes = require './routes/api'

class TaskFlowServer
  constructor: ->
    @app = express()
    @port = process.env.PORT or 3000
    @initializeDatabase()
    @initializeMiddleware()
    @initializeRoutes()
    @initializeErrorHandling()

  initializeDatabase: ->
    # Apply recommended mongoose settings and use config.options
    try
      mongoose.set 'strictQuery', false
    catch e
      # ignore if not supported

    opts = Object.assign {}, config.options or {}
    # ensure modern parser/driver options if not already set
    opts.useNewUrlParser = true unless opts.useNewUrlParser?
    opts.useUnifiedTopology = true unless opts.useUnifiedTopology?

    # Debug: log options being passed to mongoose so we can detect unsupported keys
    try
      console.log 'DB config.options:', JSON.stringify config.options or '{}'
    catch e
      console.log 'DB config.options: (could not stringify)'

    try
      console.log 'DB resolved opts:', JSON.stringify opts
    catch e
      console.log 'DB resolved opts: (could not stringify)'

    mongoose.connect config.database, opts

    mongoose.connection.on 'connected', ->
      console.log "Connected to database #{config.database}"

    mongoose.connection.on 'error', (err) ->
      console.log "Database error: #{err}"

  initializeMiddleware: ->
    @app.use helmet()
    @app.use cors()
    @app.use morgan 'combined'
    @app.use express.json()
    @app.use express.urlencoded extended: true

  initializeRoutes: ->
    @app.use '/api', apiRoutes
    
    # Health check endpoint
    @app.get '/health', (req, res) ->
      res.json 
        status: 'OK'
        timestamp: new Date().toISOString()
        uptime: process.uptime()

  initializeErrorHandling: ->
    @app.use (err, req, res, next) ->
      console.error err.stack
      res.status(500).json 
        error: 
          message: err.message
          stack: if process.env.NODE_ENV is 'development' then err.stack else undefined

  start: ->
    @app.listen @port, =>
      console.log "TaskFlow server running on port #{@port}"

# Start the server if this file is run directly
if require.main is module
  server = new TaskFlowServer()
  server.start()

module.exports = TaskFlowServer
