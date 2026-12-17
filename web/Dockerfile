# syntax=docker/dockerfile:1
# The web version built and served in a container, so it runs on Windows (or anywhere with Docker) with no
# nix-shell: the same emscripten as shell.nix (4.0.12), Ubuntu's mipsel binutils for wifi-sdr's on-chip streamer.
#   docker build -f web/Dockerfile -t kepyur-web .
#   docker run --rm -p 127.0.0.1:8080:8080 kepyur-web      # then open http://localhost:8080 in Chrome or Edge
# start-windows.cmd (in the repository's root) does both.
FROM emscripten/emsdk:4.0.12 AS build
RUN apt-get update && apt-get install -y --no-install-recommends ninja-build pkg-config binutils-mipsel-linux-gnu xxd \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY . .
# the build's id in its URLs (r/BUILD/); the start script passes the commit
ARG KEPYUR_BUILD=local
# a Windows checkout made before .gitattributes may have given the script CRLF line ends, which bash refuses
RUN sed -i 's/\r$//' scripts/build-web.sh
# emscripten's system libraries and npm's downloads are kept between builds (BuildKit cache mounts)
RUN --mount=type=cache,target=/cache/em --mount=type=cache,target=/root/.npm \
    EM_CACHE=/cache/em KEPYUR_BUILD=$KEPYUR_BUILD bash scripts/build-web.sh

FROM node:22-alpine
WORKDIR /kepyur
COPY --from=build /src/build/web/site site
COPY web/serve.mjs serve.mjs
ENV KEPYUR_HOST=0.0.0.0
EXPOSE 8080
CMD ["node", "serve.mjs", "8080", "site"]
