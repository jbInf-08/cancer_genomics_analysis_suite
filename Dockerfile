# Used by CI and local quick smoke. Editable install for development: see docs/LOCAL_HELM_QUICKSTART.md
FROM python:3.11-bookworm

ENV PYTHONDONTWRITEBYTECODE=1
ENV PIP_NO_CACHE_DIR=1

# The base image is rebuilt less often than Debian publishes security fixes, and
# `install` leaves packages it already ships at their old version. `upgrade`
# brings those up to date, which is what the fixable-CRITICAL gate in
# security.yml checks. CI passes the date as APT_REFRESH so a cached copy of this
# layer is reused for at most a day.
ARG APT_REFRESH=unset
RUN echo "apt packages as of: ${APT_REFRESH}" && \
    apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends \
    build-essential \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY pyproject.toml README.md ./
COPY CancerGenomicsSuite ./CancerGenomicsSuite

# Optional extras: add [ngs] for pysam on Linux (native wheels / build)
RUN python -m pip install --upgrade pip && \
    pip install -e ".[dev,test,ngs]"

USER nobody
CMD ["python", "-c", "import CancerGenomicsSuite; print('CancerGenomicsSuite import ok')"]
