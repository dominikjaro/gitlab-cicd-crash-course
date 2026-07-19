# Define ARG at the very top so ALL stages can share it
ARG srcDir=src

# --------- STAGE 1: The Builder ---------
FROM python:3.14-slim-bookworm AS builder
ARG srcDir 
WORKDIR /app

# 1. Install C-compilers
RUN apt-get update && apt-get install -y gcc python3-dev

# 2. Create a virtual environment and activate it
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# 3. Install packages (they will automatically go into /opt/venv)
COPY ${srcDir}/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# --------- STAGE 2: The Runtime ---------
FROM python:3.14-slim-bookworm AS runtime
ARG srcDir 
WORKDIR /app

LABEL Name="Python Flask Demo App" Version="1.4.2"
LABEL org.opencontainers.image.source="https://github.com/benc-uk/python-demoapp"

# 1. Bring over the fully baked virtual environment from the builder
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# 2. Bring over your application code straight from your Mac
COPY ${srcDir}/run.py .
COPY ${srcDir}/app ./app

EXPOSE 5000

CMD ["gunicorn", "-b", "0.0.0.0:5000", "run:app"]