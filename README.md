# TaskFlow

Advanced Task Management System - a demonstration project written in CoffeeScript.

## Structure

- `server/` - Express server and Mongoose models
- `client/` - Vanilla JS frontend written in CoffeeScript
- `gulpfile.coffee` - Build tasks (compile CoffeeScript, start dev server)
- `package.json` - Project manifest

## Requirements

- Node.js >= 14
- npm
- MongoDB running locally (or set `MONGODB_URI`)

## Install and run

1. Install dependencies:

	npm install

2. Build the CoffeeScript sources (outputs to `dist/`):

	npm run build

3. Start the server (production):

	npm start

Development workflow

- Use `npm run dev` to run the default Gulp task which will compile CoffeeScript, start the server with nodemon, and watch for changes. The Gulp pipeline writes compiled JS to `dist/` and serves `dist/server/app.js`.

Project files created

- `server/` - Express server and Mongoose models (CoffeeScript)
- `client/` - Frontend code (CoffeeScript) plus `index.html` and `styles.css`
- `gulpfile.coffee` - build/watch/serve tasks
- `package.json` - project manifest
- `.gitignore` - standard ignored files

Notes and next steps

- This is a scaffold for demonstration and learning. Recommended follow-ups before production:
  - Add authentication and authorization middleware (JWT, OAuth, or session-based)
  - Add input validation (e.g., celebrate/joi) on the API
  - Add tests for backend and frontend logic
  - Harden production settings for MongoDB connection and environment variables

