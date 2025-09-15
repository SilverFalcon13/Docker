# Dockerization for FEC eRegs

This document outlines the process of building and running the FEC eRegs application using Docker.

## Overview

This Docker setup provides a containerized environment for the FEC eRegs Django application, including its Python and Node.js dependencies. It allows for consistent and isolated development and deployment.

## Prerequisites

Before you begin, ensure you have Docker installed on your system. You can download Docker Desktop from the official Docker website: [https://www.docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop)

## Building the Docker Image

1.  Navigate to the root directory of the `fec-eregs` project in your terminal:
    ```bash
    cd /path/to/your/fec-eregs
    ```

2.  Build the Docker image. This process will install all Python and Node.js dependencies, build frontend assets, and compile static files. This might take a few minutes.
    ```bash
    docker build -t fec-eregs .
    ```
    *   `-t fec-eregs`: Tags the image with the name `fec-eregs` for easy reference.
    *   `.`: Specifies that the `Dockerfile` is located in the current directory.

## Running the Docker Container

After successfully building the image, you can run a container:

1.  Run the Docker container:
    ```bash
    docker run -p 8000:8000 fec-eregs
    ```
    *   `-p 8000:8000`: Maps port `8000` on your host machine to port `8000` inside the container. This is where the Django development server will be running.
    *   `fec-eregs`: The name of the Docker image to use.

2.  Access the application: Once the container is running and the Django server has started (you'll see output indicating the server is running), open your web browser and go to `http://localhost:8000`.

## Key Changes Made for Dockerization

During the Dockerization process, the following files were created or modified:

### `Dockerfile`

*   **Base Image**: Changed from `python:3.10-slim-buster` to `python:3.10-slim-bullseye` to resolve `apt-get update` repository issues.
*   **Environment Variables**: Updated `ENV` variables to use the `key=value` format to comply with Dockerfile best practices.
*   **Node.js Installation**: Modified to install Node.js 18.x and npm 9.x specifically, along with `git` and `grunt-cli`, to meet frontend build requirements and resolve `EBADENGINE` and `FileNotFoundError` for `grunt`.
*   **Python Dependencies**: Added `COPY eregs_extensions eregs_extensions/` before `pip install` to correctly handle the local editable package.
*   **Node.js Dependencies**: Changed `RUN npm install` to `RUN npm ci --include=dev` to ensure consistent dependency installation based on `package-lock.json` and to include development dependencies.
*   **Frontend Build**: Removed the explicit `RUN npm run build` as `python manage.py compile_frontend` handles both Node.js dependency installation and frontend compilation internally.
*   **Command to Run**: Changed `CMD` to a JSON array format for better signal handling and explicitly run Django migrations before starting the server.

### `.dockerignore`

*   Created to exclude unnecessary files and directories (e.g., `.git`, `node_modules`, `__pycache__`, `local_settings.py`) from the Docker build context, resulting in smaller and faster image builds.

### `requirements.txt`

*   **`psycopg2`**: Replaced with `psycopg2-binary==2.9.1` to avoid the need for PostgreSQL client libraries (`pg_config`) during the Docker build process.
*   **`marshmallow`**: Added `marshmallow==2.21.0` to resolve compatibility issues with `webargs`.

### `package.json`

*   **`sass`**: Added `sass: "^1.32.8"` as a `devDependency` to explicitly include it for the frontend build process.

### `fec_eregs/settings/dev.py`

*   **Database Configuration**: Modified to use SQLite as the default database for local development if the `DATABASE_URL` environment variable is not set, preventing `ImproperlyConfigured` errors.
*   **`ALLOWED_HOSTS`**: Restored common local development hosts.
*   **`SEARCH_HANDLER`**: Added `SEARCH_HANDLER = 'fec_eregs.views.dummy_search_view'` to temporarily override the search handler to a dummy view, resolving an `ImportError` related to a missing `search` attribute in `regcore_read.views.haystack_search`.

### `fec_eregs/views.py`

*   Created a `dummy_search_view` to serve as a placeholder for the `SEARCH_HANDLER` in `fec_eregs/settings/dev.py`, allowing the application to start without crashing on the search functionality.
