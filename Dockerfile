FROM ghcr.io/agent-infra/sandbox:latest

# Install Gemini CLI globally
# Run as root to install global npm package
USER root
RUN npm install -g @google/gemini-cli

# Verify installation
RUN gemini --version

# Don't switch users - let the base image's default user take effect
# The base sandbox image should already have the necessary CMD/ENTRYPOINT
# for running the FastAPI server, so we don't override it
# Note: Gemini settings will be created at runtime after the gem user is initialized
