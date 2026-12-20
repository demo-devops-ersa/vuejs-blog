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

Saat push ke branch `development`, `testing`, `staging`, atau `master`:
1. Menjalankan `vue-tsc` dan `vite build`.
2. Build & push Docker image ke `ghcr.io/<owner>/<repo>` dengan tag terpisah per environment agar tidak bentrok:
   - `development` → `:development` dan `:vYYYY.MM.DD-<short-sha>-development`
   - `testing` → `:testing` dan `:vYYYY.MM.DD-<short-sha>-testing`
   - `staging` → `:staging` dan `:vYYYY.MM.DD-<short-sha>-staging`
   - `master` (`production`) → `:latest`, `:production`, dan `:vYYYY.MM.DD-<short-sha>`
3. Membuat Git Tag dan GitHub Release otomatis (non-`master` ditandai sebagai prerelease).
