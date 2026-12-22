<script setup lang="ts">
import { onMounted, ref } from "vue";

interface Post {
  id: number;
  title: string;
  content: string;
  author: string;
  created_at: string;
}

interface Comment {
  id: string;
  author: string;
  body: string;
  created_at: string;
}

interface PostDetail {
  post: Post;
  views: number;
  comments: Comment[];
}

declare global {
  interface Window {
    __ENV__?: { APP_ENV?: string; API_BASE_URL?: string; CMS_URL?: string };
  }
}

const appEnv =
  window.__ENV__?.APP_ENV ||
  import.meta.env.VITE_APP_ENV ||
  "local";

function stripTrailingSlashes(url: string): string {
  let end = url.length;
  while (end > 0 && url[end - 1] === "/") {
    end--;
  }
  return url.slice(0, end);
}

const apiBaseUrl = stripTrailingSlashes(
  window.__ENV__?.API_BASE_URL ||
    import.meta.env.VITE_API_BASE_URL ||
    "http://localhost:8080"
);

const cmsUrl = stripTrailingSlashes(
  window.__ENV__?.CMS_URL ||
    import.meta.env.VITE_CMS_URL ||
    "http://localhost:3000"
);

const posts = ref<Post[]>([]);
const selected = ref<PostDetail | null>(null);
const loading = ref(false);
const error = ref("");

const commentAuthor = ref("");
const commentBody = ref("");

async function fetchPosts() {
  loading.value = true;
  error.value = "";
  try {
    const res = await fetch(`${apiBaseUrl}/api/posts`);
    if (!res.ok) {
      const data = await res.json().catch(() => ({}));
      throw new Error(data.error || `HTTP ${res.status}`);
    }
    posts.value = await res.json();
  } catch (e) {
    error.value = e instanceof Error ? e.message : "Failed to load posts";
  } finally {
    loading.value = false;
  }
}

async function openPost(id: number) {
  error.value = "";
  try {
    const res = await fetch(`${apiBaseUrl}/api/posts/${id}`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    selected.value = await res.json();
  } catch (e) {
    error.value = e instanceof Error ? e.message : "Failed to load post";
  }
}

async function addComment() {
  if (!selected.value || !commentBody.value.trim()) return;
  const id = selected.value.post.id;
  const res = await fetch(`${apiBaseUrl}/api/posts/${id}/comments`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      author: commentAuthor.value,
      body: commentBody.value,
    }),
  });
  if (res.ok) {
    commentAuthor.value = "";
    commentBody.value = "";
    await openPost(id);
  }
}

onMounted(fetchPosts);
</script>

<template>
  <main style="font-family: system-ui, sans-serif; max-width: 760px; margin: 0 auto; padding: 2rem 1rem;">
    <header style="margin-bottom: 1.5rem; display: flex; justify-content: space-between; align-items: flex-start; flex-wrap: wrap; gap: 1rem;">
      <div>
        <h1 style="margin: 0;">
          Vue.js Public Blog
          <span style="font-size: 0.8rem; padding: 0.15rem 0.5rem; background: #e2e8f0; border-radius: 999px; vertical-align: middle;">
            {{ appEnv }}
          </span>
        </h1>
        <p style="color: #475569; margin: 0.25rem 0 0; font-size: 0.9rem;">
          API: <code>{{ apiBaseUrl }}</code>
        </p>
      </div>
      <a
        :href="cmsUrl"
        target="_blank"
        rel="noreferrer"
        style="padding: 0.5rem 0.9rem; background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; border-radius: 6px; text-decoration: none; font-size: 0.875rem; font-weight: 500;"
      >
        Open CMS Admin &rarr;
      </a>
    </header>

    <p v-if="error" style="color: #dc2626; background: #fef2f2; padding: 0.75rem; border-radius: 6px;">
      {{ error }}
    </p>

    <section v-if="selected" style="border: 1px solid #cbd5e1; border-radius: 8px; padding: 1.25rem;">
      <button @click="selected = null" style="margin-bottom: 1rem; cursor: pointer;">
        &larr; Back to posts
      </button>
      <h2 style="margin-top: 0;">{{ selected.post.title }}</h2>
      <p style="color: #64748b; font-size: 0.9rem;">
        By {{ selected.post.author }} &middot; Views (MongoDB): <strong>{{ selected.views }}</strong>
      </p>
      <p style="white-space: pre-wrap;">{{ selected.post.content }}</p>

      <hr style="margin: 1.5rem 0;" />
      <h3>Comments ({{ selected.comments.length }})</h3>
      <form @submit.prevent="addComment" style="display: grid; gap: 0.5rem; margin-bottom: 1rem;">
        <label for="comment-author" style="font-size: 0.875rem; font-weight: 500;">Your Name</label>
        <input id="comment-author" v-model="commentAuthor" placeholder="Your name (optional)" style="padding: 0.5rem;" />
        <label for="comment-body" style="font-size: 0.875rem; font-weight: 500;">Comment</label>
        <textarea id="comment-body" v-model="commentBody" placeholder="Write a comment..." required style="padding: 0.5rem;"></textarea>
        <button type="submit" style="padding: 0.5rem; cursor: pointer;">Post Comment</button>
      </form>
      <div v-for="c in selected.comments" :key="c.id" style="padding: 0.5rem 0; border-top: 1px solid #e2e8f0;">
        <strong>{{ c.author }}</strong>: {{ c.body }}
      </div>
    </section>

    <template v-else>
      <p v-if="loading">Loading posts...</p>
      <p v-else-if="!error && posts.length === 0" style="color: #64748b;">
        No posts published yet. Create posts or run the seeder from the
        <a :href="cmsUrl" target="_blank" rel="noreferrer" style="color: #2563eb;">CMS Admin</a>.
      </p>
      <div style="display: grid; gap: 1rem;">
        <article
          v-for="post in posts"
          :key="post.id"
          style="padding: 1rem; border: 1px solid #e2e8f0; border-radius: 8px; cursor: pointer;"
          @click="openPost(post.id)"
        >
          <h3 style="margin: 0 0 0.25rem; color: #2563eb;">{{ post.title }}</h3>
          <small style="color: #64748b;">By {{ post.author }}</small>
          <p style="margin-bottom: 0;">{{ post.content.slice(0, 140) }}...</p>
        </article>
      </div>
    </template>
  </main>
</template>
