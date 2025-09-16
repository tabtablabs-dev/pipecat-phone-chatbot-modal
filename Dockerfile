FROM dailyco/pipecat-base:latest

# Enable bytecode compilation
ENV UV_COMPILE_BYTECODE=1

# Copy from the cache instead of linking since it's a mounted volume
ENV UV_LINK_MODE=copy

# Install ffmpeg so pydub (used by Cartesia SDK) can find it
RUN set -eux; \
    if command -v apt-get >/dev/null 2>&1; then \
        apt-get update && apt-get install -y --no-install-recommends ffmpeg && rm -rf /var/lib/apt/lists/*; \
    elif command -v apk >/dev/null 2>&1; then \
        apk add --no-cache ffmpeg; \
    elif command -v dnf >/dev/null 2>&1; then \
        dnf install -y ffmpeg && dnf clean all; \
    else \
        echo "No supported package manager found for ffmpeg" >&2; \
        exit 1; \
    fi

# Help pydub locate ffmpeg explicitly
ENV FFMPEG_BINARY=ffmpeg

# Install the project's dependencies using the lockfile and settings
RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    uv sync --locked --no-install-project --no-dev

# Copy the application code
COPY ./bot.py bot.py
