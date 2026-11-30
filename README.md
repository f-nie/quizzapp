# quizzapp

Gravity Quiz App for number estimation questions. It shows a question to multiple players and lets them provide their estimation. A ranking of all answers is created and each winner (in case of a tie, the first answer wins) is stored in a database for statistics.

## How to run
### In a docker container
- Create docker image:  ```./build.sh```
	- Optional: set the environment variable QUIZZAPP_IMAGE_REPOSITORY to use a custom tag for the image and automatically push the image to the provided container registry
- Either:
    - Use ```compose.yaml``` to automatically create and link a Docker volume for persistency and run the container
    - Manually
        - Create volume: ```docker volume create quizzapp_db```
        - Run container: ```docker run -d -p 3000:3000 --name quizzapp-container -v quizzapp_db:/app/db quizzapp```


### Automatic image builds with GitHub Actions
For testing, the workflow in `.github/workflows/build-image.yaml` builds and publishes a Docker image on every push to `feat/6-create-a-github-build-action`, including merged pull requests. It can also be started manually on this branch from the Actions tab once the workflow exists on the default branch.

It uses GitHub's hosted `ubuntu-latest` runner and publishes a multi-architecture image (`linux/amd64` and `linux/arm64`) to GitHub Container Registry (GHCR). The image repository is automatically derived from the GitHub repository's owner and name, lowercased:

- `ghcr.io/<owner>/<repository>:latest`
- `ghcr.io/<owner>/<repository>:sha-<full-commit-sha>`

No custom runner, registry variables, or additional secrets are needed. Authentication uses the built-in `GITHUB_TOKEN` with `contents: read` and `packages: write` permissions. GitHub Actions must be enabled, and repository/organization policies must allow package publishing. If a package with the same name already exists, grant this repository write access in the package's Actions access settings.

To deploy a published image, replace `quizzapp:latest` in `compose.yaml` with `ghcr.io/<owner>/<repository>:latest`. GHCR packages are private by default; either make the package public or run `docker login ghcr.io` using an account and token with `read:packages` permission before pulling.

This workflow builds and publishes images only; it does not redeploy the application. The `.dockerignore` file excludes local environment secrets, database contents, logs, and dependencies from the build context.

### Locally
#### Prerequisites
- Install node.js including npm (see platform specific documentation on [Node.js website](https://nodejs.org/en/download)).
- Install ts-node to be able to execute Typescript files: ```npm install -g ts-node```

#### Install dependencies
- Run ```npm install```

#### Start app
- Run ```ts-node src/start.ts```
- ```./start.sh``` starts the app and writes all output into ```logs.log```file

## UIs
- Host UI: http://localhost:3000/host
- Player UI: http://localhost:3000/player
- Listing of question history: http://localhost:3000/statistics

## AI question generation
The host UI features a button to generate quiz questions via the Gemini API. To enable it, a valid API key must be provided.

Get an API key at [aistudio.google.com](https://aistudio.google.com).

### Docker deployment
Create a `.env` file next to `compose.yaml`:
```
GEMINI_API_KEY=your-api-key-here
```
The key is passed to the container via the `environment` section in `compose.yaml`. Without it, the AI button is disabled.

### Local setup
Set the environment variable before starting the app:
```sh
GEMINI_API_KEY=your-api-key-here ts-node src/start.ts
```

## How to manually add an entry to the database

```sh
ts-node src/addWinner.ts <date> <question> <solution> <closest answer> <winner>
```

e.g.

```sh
ts-node src/addWinner.ts "31.12.2024" "How many days did this year have?" 366 365 Martina
```
