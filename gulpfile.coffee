gulp = require 'gulp'
coffee = require 'gulp-coffee'
uglify = require 'gulp-uglify'
concat = require 'gulp-concat'
clean = require 'gulp-clean'
nodemon = require 'gulp-nodemon'
livereload = require 'gulp-livereload'

paths =
  scripts:
    src: ['client/**/*.coffee', 'server/**/*.coffee']
    dest: 'dist/'

# Clean distribution directory
gulp.task 'clean', ->
  gulp.src('dist/*', read: false)
    .pipe(clean())

# Compile CoffeeScript files
gulp.task 'scripts', ->
  # Client-side scripts
  gulp.src('client/**/*.coffee')
    .pipe(coffee(bare: true))
    .pipe(uglify())
    .pipe(gulp.dest('dist/client'))
    .pipe(livereload())
  
  # Server-side scripts (no uglify for Node.js)
  gulp.src('server/**/*.coffee')
    .pipe(coffee(bare: true))
    .pipe(gulp.dest('dist/server'))

# Watch for changes
gulp.task 'watch', ->
  livereload.listen()
  gulp.watch paths.scripts.src, ['scripts']

# Start development server
gulp.task 'serve', ->
  nodemon
    script: 'dist/server/app.js'
    watch: 'dist/server'
    ext: 'js'
    env: 'NODE_ENV': 'development'

# Default task
gulp.task 'default', gulp.series('clean', 'scripts', 'serve', 'watch')
