# Vue.js Static Blog (`vuejs-blog`)

Frontend static website berbasis **Vue 3 + Vite + TypeScript** yang di-serve menggunakan **Nginx** dengan runtime environment injection (`API_BASE_URL`) sehingga image yang sama dapat berjalan di laptop maupun Kubernetes.

## Local Development (Docker Compose)

Pastikan `golang-blog-api` sudah berjalan di `http://localhost:8080`, lalu jalankan:

```bash
cp .env.example .env
docker compose up --build
```

Akses website di `http://localhost:8081` (healthcheck Nginx di `/healthz`).

## CI/CD (GitHub Actions)

Workflow dipisah per environment (`cicd-{env}.yaml`) dan per scope kualitas/keamanan (`scan-{scope}.yaml`) di `.github/workflows/`. Keempat scan (`scan-sonarqube.yaml`, `scan-secret.yaml`, `scan-dependency.yaml`, `scan-iac.yaml`) berjalan paralel pada Pull Request (`scan-pr.yaml`), lalu digabung menjadi satu laporan terpadu oleh `scan-report.yaml`. Workflow `cicd-{env}.yaml` pada `push` langsung menjalankan build/push/release tanpa mengulang scan (gunakan branch protection wajib PR + status check scan di GitHub):

| Branch | Environment | Workflow | Docker Image Tags (`ghcr.io/<owner>/vuejs-blog`) | GitHub Release |
| :--- | :--- | :--- | :--- | :--- |
| `development` | `development` | `.github/workflows/cicd-development.yaml` | `:development`, `:development-<ddmmyy>-<shortsha>` | - |
| `testing` | `testing` | `.github/workflows/cicd-testing.yaml` | `:testing`, `:testing-<ddmmyy>-<shortsha>` | - |
| `staging` | `staging` | `.github/workflows/cicd-staging.yaml` | `:staging`, `:staging-<ddmmyy>-<shortsha>` | - |
| `master` | `production` | `.github/workflows/cicd-production.yaml` | `:production`, `:production-<ddmmyy>-<shortsha>`, `:latest` | `production-<ddmmyy>-<shortsha>` |
