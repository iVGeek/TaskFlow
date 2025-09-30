module.exports =
  database: process.env.MONGODB_URI or 'mongodb://localhost:27017/taskflow'
  options:
    # autoIndex is a mongoose-level option
    autoIndex: false
    # Use modern driver option names; leave poolSize to driver default or use 'maxPoolSize'
    maxPoolSize: 10
    # Other modern options are controlled by mongoose.connect flags (e.g. useUnifiedTopology)
