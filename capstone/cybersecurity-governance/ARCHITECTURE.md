# Architecture — Local VM
```mermaid
flowchart TD
  GH[GitHub master / protect-master] --> Gate[Deploy gate / Checkov]
  Gate --> Deploy[week-7/deploy.sh / OpenTofu]
  subgraph VM[Ubuntu Local VM]
    Deploy --> K
    subgraph K[k3s cluster]
      W[web :8080 / UID 10001] -->|TCP 5432| D[db]
      E[db-exporter] -->|TCP 5432| D
      P[Prometheus / monitoring] --> W
      N[db-clients NetworkPolicy] -. protects .-> D
    end
    S[Host CLI scanners and evidence collector] --> K
    S --> F[Timestamped evidence / controls / risk register]
    I[Docker image / week-4-web] --> S
  end
  GH --> S
```
No new paid services or permanent pods. The diagram represents the assignment baseline; confirm actual workload names and scraping targets on the VM. No namespace-wide default deny is assumed.
