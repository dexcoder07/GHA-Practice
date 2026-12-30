# Node.js + Java (JDK) in one image
# Versions can be overridden at build time:
#   docker build --build-arg NODE_VERSION=22 --build-arg JAVA_VERSION=17 -t node-java .

ARG NODE_VERSION=24
ARG JAVA_VERSION=21

# Stage 1: official Node.js image, used only as the source of the Node binaries
FROM node:${NODE_VERSION}-bookworm-slim AS node

# Stage 2: final image, based on the official Eclipse Temurin JDK (Ubuntu)
FROM eclipse-temurin:${JAVA_VERSION}-jdk

# Copy Node.js and npm from the Node image
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules

# Recreate the npm / npx symlinks
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# Fail the build early if either tool is missing or broken
RUN node --version && npm --version && java -version && javac -version

# Run as a non-root user
RUN useradd --create-home --shell /bin/bash app
USER app
WORKDIR /home/app

CMD ["bash"]
