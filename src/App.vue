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
    __ENV__?: { API_BASE_URL?: string };
  }
}

const apiBaseUrl =
  window.__ENV__?.API_BASE_URL ||
  import.meta.env.VITE_API_BASE_URL ||
  "http://localhost:8080";

const posts = ref<Post[]>([]);
const selected = ref<PostDetail | null>(null);
const loading = ref(false);
const error = ref("");

const newTitle = ref("");
const newAuthor = ref("");
const newContent = ref("");

const commentAuthor = ref("");
const commentBody = ref("");

async function fetchPosts() {
  loading.value = true;
  error.value = "";
  try {
    const res = await fetch(`${apiBaseUrl}/api/posts`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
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

async function createPost() {
  if (!newTitle.value.trim() || !newContent.value.trim()) return;
  const res = await fetch(`${apiBaseUrl}/api/posts`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      title: newTitle.value,
      author: newAuthor.value,
      content: newContent.value,
    }),
  });
  if (res.ok) {
    newTitle.value = "";
    newAuthor.value = "";
    newContent.value = "";
    await fetchPosts();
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
    <header style="margin-bottom: 1.5rem;">
      <h1 style="margin: 0;">Vue.js Static Blog</h1>
      <p style="color: #475569; margin: 0.25rem 0 0;">
        Connected to Golang Blog API: <code>{{ apiBaseUrl }}</code>
      </p>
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
      <form
        @submit.prevent="createPost"
        style="display: grid; gap: 0.5rem; padding: 1rem; border: 1px solid #e2e8f0; border-radius: 8px; margin-bottom: 1.5rem;"
      >
        <h2 style="margin: 0;">New Post</h2>
        <label for="post-title" style="font-size: 0.875rem; font-weight: 500;">Title</label>
        <input id="post-title" v-model="newTitle" placeholder="Title" required style="padding: 0.5rem;" />
        <label for="post-author" style="font-size: 0.875rem; font-weight: 500;">Author</label>
        <input id="post-author" v-model="newAuthor" placeholder="Author (optional)" style="padding: 0.5rem;" />
        <label for="post-content" style="font-size: 0.875rem; font-weight: 500;">Content</label>
        <textarea id="post-content" v-model="newContent" placeholder="Content" rows="3" required style="padding: 0.5rem;"></textarea>
        <button type="submit" style="padding: 0.5rem; cursor: pointer;">Publish</button>
      </form>

      <p v-if="loading">Loading posts...</p>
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
