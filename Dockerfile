FROM python:3.13-slim@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    FLASK_APP=bootstrap.py \
    DATABASE_URL=sqlite:////app/data/app.db

WORKDIR /app

# Dependencies first, so code-only changes reuse this layer.
COPY requirements.txt requirements-server.txt ./
RUN pip install --no-cache-dir -r requirements.txt -r requirements-server.txt

# Code stays root-owned (read-only to the app); only data/ is writable.
COPY app ./app
COPY migrations ./migrations
COPY bootstrap.py seed.py ./
RUN useradd --system --uid 10001 app && install -d -o app /app/data
USER 10001

# Declared last: it changes every commit and would invalidate the cache above.
ARG GIT_SHA=dev
ENV GIT_SHA=$GIT_SHA

EXPOSE 8000
CMD ["sh", "-c", "flask db upgrade && python seed.py && exec gunicorn app:app -b 0.0.0.0:${PORT:-8000} -w 2 --access-logfile -"]
