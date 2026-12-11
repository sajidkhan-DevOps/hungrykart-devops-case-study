# CI/CD

## Today: Docker Compose on a VM

Production runs with Docker Compose on one Ubuntu server. A release is `git pull` plus `docker compose up -d --build` by the `deploy` user (see [release-process.md](release-process.md)).

## Container path: AKS + ACR

The same images can run on Azure Kubernetes Service. The infrastructure is defined in Terraform and the pipeline is GitHub Actions:

```mermaid
flowchart LR
    PR["push to main"] --> T["tests"]
    T --> B["docker build<br/>backend + admin"]
    B --> P["push to ACR<br/>tag = git SHA"]
    P --> K["kubectl apply<br/>rollout status"]
```

- **Terraform** creates the resource group, Azure Container Registry and AKS cluster. The cluster pulls from ACR with its managed identity (`AcrPull`), so no registry password exists.
- **GitHub Actions** builds both images, tags them with the commit SHA, pushes them to ACR and rolls them out.
- Azure login uses **OIDC**, so there is no Azure secret stored in GitHub.

A simplified version of the workflow is in [samples/.github/workflows/build-deploy.example.yml](../samples/.github/workflows/build-deploy.example.yml).
A complete, runnable version of this pattern with dev/prod environments is in my public repo [azure-aks-multi-env](https://github.com/sajidkhan-DevOps/azure-aks-multi-env).
