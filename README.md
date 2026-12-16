# Container Orchestration & Automation

A production-oriented reference implementation demonstrating practical Docker, Kubernetes, Ansible, and Watchtower operations.

This repository is intentionally structured as an engineering portfolio: the emphasis is on repeatable operations, observability, failure analysis, configuration management, lifecycle automation, and safe deployment patterns.

## Capabilities demonstrated

### Docker
- Multi-stage image construction
- Non-root runtime
- Health checks
- Deterministic Python application packaging
- Environment-driven configuration
- Container lifecycle inspection
- Resource and process inspection
- Structured logging
- Failure diagnosis
- Image tagging and reproducible builds

### Kubernetes
- Deployments and replica management
- Services and internal networking
- ConfigMaps and Secrets
- Resource requests and limits
- Readiness and liveness probes
- Rolling updates
- Pod scheduling inspection
- Events, logs, and describe-based troubleshooting
- Graceful termination
- Security context
- Kubernetes-native configuration

### Ansible
- YAML playbook structure
- Variables and defaults
- Facts
- Registered command results
- Return codes and stdout/stderr handling
- Conditionals
- Loops
- Handlers
- Templates
- Idempotent configuration
- Check mode
- Diff mode
- Assertions
- Low-level operating-system and container inspection

### Watchtower
- Automated Docker image lifecycle management
- Explicit opt-in container monitoring
- Automatic cleanup of superseded images
- Restart policy
- Docker socket integration
- Controlled polling interval

## Architecture

```text
                         ┌──────────────────────┐
                         │       Operator       │
                         └──────────┬───────────┘
                                    │
                 ┌──────────────────┼──────────────────┐
                 │                  │                  │
                 ▼                  ▼                  ▼
             Docker CLI          kubectl           Ansible
                 │                  │                  │
                 ▼                  ▼                  ▼
          Container Runtime   Kubernetes API   Host Configuration
                 │                  │                  │
                 └──────────────┬───┴──────────────────┘
                                │
                                ▼
                       Application Workload
                                │
                                ▼
                         Watchtower Lifecycle
```

## Quick start

### Build the application image

```bash
docker build -t container-automation:1.0 ./docker
```

Run it:

```bash
docker run -d \
  --name container-automation \
  -p 8080:8080 \
  --label=com.centurylinklabs.watchtower.enable=true \
  container-automation:1.0
```

Validate:

```bash
curl http://localhost:8080/health
docker ps
docker logs container-automation
docker inspect container-automation
docker stats --no-stream container-automation
```

## Operational inspection

The repository includes a repeatable inspection command:

```bash
./scripts/container-inspect.sh container-automation
```

It collects:

- container state
- image
- restart count
- exit status
- health status
- process information
- recent logs
- network metadata
- mounted volumes
- resource consumption

## Failure analysis

Run the controlled failure scenario:

```bash
./scripts/failure-analysis.sh
```

The scenario intentionally exits with a non-zero status and demonstrates an operational workflow:

```text
state → exit code → logs → process state → configuration → cleanup
```

The purpose is to demonstrate diagnosis rather than merely restarting a failed workload.

## Kubernetes deployment

Apply the complete workload:

```bash
kubectl apply -f kubernetes/
```

Inspect:

```bash
kubectl get deployment
kubectl get pods -o wide
kubectl get service
kubectl get events --sort-by=.lastTimestamp
```

Inspect application behavior:

```bash
kubectl logs deployment/container-automation
kubectl describe deployment container-automation
kubectl describe pods -l app=container-automation
```

Local access:

```bash
kubectl port-forward service/container-automation 8080:80
curl http://localhost:8080/health
```

## Rolling update demonstration

Build a new image:

```bash
docker build -t container-automation:1.1 ./docker
```

For a local Kubernetes environment, make the image available to the cluster according to the runtime in use, then update:

```bash
kubectl set image deployment/container-automation \
  app=container-automation:1.1
```

Observe:

```bash
kubectl rollout status deployment/container-automation
kubectl rollout history deployment/container-automation
```

Rollback if required:

```bash
kubectl rollout undo deployment/container-automation
```

This demonstrates deployment state management without treating a rollout as an irreversible action.

## Ansible automation

Execute:

```bash
ansible-playbook \
  -i ansible/inventory.ini \
  ansible/site.yml
```

Validate safely first:

```bash
ansible-playbook \
  -i ansible/inventory.ini \
  ansible/site.yml \
  --check --diff
```

The playbook demonstrates:

- host fact collection
- command execution
- `register`
- nested registered values
- return-code handling
- conditional execution
- iteration
- assertions
- templating
- handlers
- idempotent file management
- Docker runtime inspection

The resulting operational report is written to:

```text
/tmp/container-automation-report.txt
```

## Understanding Ansible registered data

The playbook captures command execution into variables such as:

```yaml
register: kernel_result
```

The result can then be consumed structurally:

```yaml
kernel_result.rc
kernel_result.stdout
kernel_result.stderr
kernel_result.cmd
```

This is useful for making automation respond to actual system state instead of assuming a command succeeded.

## Watchtower

Start Watchtower:

```bash
docker compose -f watchtower/docker-compose.yml up -d
```

Inspect:

```bash
docker compose -f watchtower/docker-compose.yml logs -f
```

Only containers explicitly labeled for Watchtower are monitored.

This avoids unintentionally turning every Docker workload on a host into an automatically updated workload.

## Engineering considerations

Automatic image replacement is intentionally treated as a lifecycle mechanism rather than a complete deployment strategy.

For production systems, pair automated updates with:

- immutable image references
- image signing or verification
- vulnerability scanning
- controlled promotion
- health checks
- rollback procedures
- registry authentication
- change tracking
- observability
- resource limits
- least-privilege execution

## Troubleshooting methodology

When a workload fails, the repository follows a consistent diagnostic order:

1. Establish current state.
2. Determine whether the failure is startup, runtime, networking, or dependency related.
3. Read application and platform logs.
4. Inspect exit codes and events.
5. Inspect processes and resource consumption.
6. Verify configuration and environment.
7. Validate networking and service discovery.
8. Correct the smallest necessary component.
9. Re-test.
10. Confirm the recovered state.

This approach is designed to demonstrate operational reasoning across the container stack.
