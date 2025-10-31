# Remote Agent Sandbox Image with Gemini CLI

This Docker image extends the base agent-sandbox image with Gemini CLI pre-installed.

## Base Image

- **From**: `ghcr.io/agent-infra/sandbox:latest`
- **Adds**: Gemini CLI installed globally via npm

## Building the Image

### Using Cloud Build (Recommended)

```bash
gcloud builds submit --config cloudbuild.yaml .
```

This will:
- Build the image
- Tag it with both `:latest` and `:$SHORT_SHA`
- Push to Artifact Registry at `us-central1-docker.pkg.dev/agent-sandbox-476202/agent-sandbox/sandbox-runtime`

### Local Build

```bash
docker build -t sandbox-runtime:local .
```

## Image Contents

- Base sandbox runtime (FastAPI server with /execute, /upload, /download endpoints)
- Node.js and npm (from base image)
- Gemini CLI installed globally

## Usage

This image can be used in agent-sandbox Sandbox resources:

```yaml
apiVersion: agents.x-k8s.io/v1alpha1
kind: Sandbox
metadata:
  name: my-gemini-sandbox
  labels:
    user: alice
spec:
  podTemplate:
    spec:
      containers:
      - name: sandbox-runtime
        image: us-central1-docker.pkg.dev/agent-sandbox-476202/agent-sandbox/sandbox-runtime:latest
        ports:
        - containerPort: 8888
```

## Testing

Once deployed as a sandbox, you can execute Gemini CLI commands:

```bash
# Via the proxy
curl -X POST http://PROXY_IP/alice/my-gemini-sandbox/execute \
  -H "Content-Type: application/json" \
  -d '{"command": "gemini --version"}'

# Via Gemini CLI extension
/remote:prompt my-gemini-sandbox "gemini --version"
```

## Updates

To update the image:

1. Make changes to Dockerfile
2. Run Cloud Build: `gcloud builds submit --config cloudbuild.yaml .`
3. Restart sandboxes to pick up new image: `kubectl rollout restart sandbox/my-gemini-sandbox`
