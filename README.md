# CD/CI Tutorial Sample Application ⚙

[![CI/CD](https://github.com/rehanpeiris58/ci-cd-tutorial-sample-app/actions/workflows/ci-cd.yml/badge.svg?branch=master)](https://github.com/rehanpeiris58/ci-cd-tutorial-sample-app/actions/workflows/ci-cd.yml)

**NOTE:** This code was written for an
[article](https://medium.com/rockedscience/docker-ci-cd-pipeline-with-github-actions-6d4cd1731030)
in the **RockedScience** publication on Medium.

## Description

This sample Python REST API application was written for a tutorial on implementing Continuous Integration and Delivery pipelines.

It demonstrates how to:

 * Write a basic REST API using the [Flask](http://flask.pocoo.org) microframework
 * Basic database operations and migrations using the Flask wrappers around [Alembic](https://bitbucket.org/zzzeek/alembic) and [SQLAlchemy](https://www.sqlalchemy.org)
 * Write automated unit tests with [unittest](https://docs.python.org/2/library/unittest.html)

Also:

 * How to use [GitHub Actions](https://github.com/features/actions)

## Requirements

 * `Python 3.13`
 * `Pip`
 * `virtualenv`, or `conda`, or `miniconda`

The `psycopg2` package does require `libpq-dev` and `gcc`.
To install them (with `apt`), run:

```sh
$ sudo apt-get install libpq-dev gcc
```

## Installation

With `virtualenv`:

```sh
$ python -m venv venv
$ source venv/bin/activate
$ pip install -r requirements.txt
```

With `conda` or `miniconda`:

```sh
$ conda env create -n ci-cd-tutorial-sample-app python=3.13
$ source activate ci-cd-tutorial-sample-app
$ pip install -r requirements.txt
```

Optional: set the `DATABASE_URL` environment variable to a valid SQLAlchemy connection string. Otherwise, a local SQLite database will be created.

Initalize and seed the database:

```sh
$ flask db upgrade
$ python seed.py
```

## Running tests

Run:

```sh
$ python -m unittest discover
```

## Running the application

### Running locally

Run the application using the built-in Flask server:

```sh
$ flask run
```

### Running on a production server

Run the application using `gunicorn`:

```sh
$ pip install -r requirements-server.txt
$ gunicorn app:app
```

To set the listening address and port, run:

```
$ gunicorn app:app -b 0.0.0.0:8000
```

## Running on Docker

Run:

```
$ docker build -t ci-cd-tutorial-sample-app:latest .
$ docker run -d -p 8000:8000 ci-cd-tutorial-sample-app:latest
```

## CI/CD and staging

Staging: <https://ci-cd-tutorial-sample-app-latest-master.onrender.com> (`/health`, `/version`, `/menu`).
It runs on Render's free tier, so the first request after an idle period is slow.

The pipeline is [`.github/workflows/ci-cd.yml`](.github/workflows/ci-cd.yml):

1. `test`: lint, database migration and unit tests, on every push and pull request.
2. `build-image`: build the Docker image and scan it with Trivy. On `master`, push that same image to GHCR.
3. `deploy-staging` (`master` only): deploy the image to Render by digest, wait for `/version` to report the commit,
   then run [`scripts/smoke.sh`](scripts/smoke.sh). If that fails after a deploy, redeploy the last good image.
