FROM python:3.12-bookworm

RUN export DEBIAN_FRONTEND=noninteractive && apt-get update && apt-get -y install git curl wget vim tmux
RUN wget https://www.arnaudmorin.fr/tmux.conf -O /root/.tmux.conf

COPY --from=ghcr.io/astral-sh/uv:0.13.10 /uv /uvx /bin/

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never

WORKDIR /opt/notification-queue

# Install dependencies first so this layer is cached when only the code changes
COPY pyproject.toml uv.lock README.md ./
RUN uv sync --locked --no-install-project --no-dev

COPY . .
RUN uv sync --locked --no-dev

ENV PATH="/opt/notification-queue/.venv/bin:$PATH"

EXPOSE 8082

CMD ["/opt/notification-queue/start.sh"]
