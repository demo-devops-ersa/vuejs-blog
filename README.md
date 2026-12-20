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

Workflow dipisah per environment di `.github/workflows/` dan berjalan otomatis saat `push` (langsung build & push Docker image, dengan `cancel-in-progress: true`):

| Branch | Environment | Workflow | Docker Image Tags (`ghcr.io/<owner>/vuejs-blog`) | GitHub Release |
| :--- | :--- | :--- | :--- | :--- |
| `development` | `development` | `.github/workflows/development.yaml` | `:development`, `:development-<ddmmyy>-<shortsha>` | - |
| `testing` | `testing` | `.github/workflows/testing.yaml` | `:testing`, `:testing-<ddmmyy>-<shortsha>` | - |
| `staging` | `staging` | `.github/workflows/staging.yaml` | `:staging`, `:staging-<ddmmyy>-<shortsha>` | - |
| `master` | `production` | `.github/workflows/production.yaml` | `:production`, `:production-<ddmmyy>-<shortsha>`, `:latest` | `production-<ddmmyy>-<shortsha>` |
