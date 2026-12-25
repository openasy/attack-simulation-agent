# syntax=docker/dockerfile:1

# The agent needs no tool of its own: it runs the benign tests of its own built-in pack with Node and the usual host
# programs (whoami, uname, id). Debian slim rather than distroless, as for the other agents, so those programs are
# present. The agent has no runtime dependencies: Node runs the TypeScript sources directly.
FROM ghcr.io/openasy/base-agent:0.1.0
RUN chmod 0700 /data
COPY package.json ./
COPY agent ./agent
# The agent's secret lives sealed in /data. It runs as an unprivileged user and takes no inbound work: it only asks
# the server for assignments and reports what it did (ADR 0022, 0023, 0072).
ENV ATTACKSIM_AGENT_STATE=/data/agent.state HOST_ROOT=/host
VOLUME /data
USER node
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s \
  CMD ["node", "-e", "fetch('http://127.0.0.1:2812/healthz').then(r => process.exit(r.ok ? 0 : 1), () => process.exit(1))"]
