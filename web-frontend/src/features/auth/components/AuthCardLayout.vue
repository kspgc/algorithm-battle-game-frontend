<script setup lang="ts">
interface Props {
  title: string
  footerPrompt: string
  footerLinkText: string
  footerLinkTo: string
}

defineProps<Props>()
</script>

<template>
  <main class="auth-container">
    <div class="auth-box">
      <header class="auth-header">
        <RouterLink to="/" class="back-link">&lt; HOME</RouterLink>
        <h1 class="auth-title">{{ title }}</h1>
      </header>

      <slot />

      <footer class="auth-footer">
        <span>{{ footerPrompt }}</span>
        <RouterLink :to="footerLinkTo" class="switch-link">
          {{ footerLinkText }}
        </RouterLink>
      </footer>
    </div>
  </main>
</template>

<style scoped>
.auth-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem;
}

.auth-box {
  width: 100%;
  max-width: 420px;
  padding: 2.5rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
}

.auth-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 2rem;
}

.back-link {
  font-family: var(--font-mono);
  font-size: 0.8rem;
  color: var(--text-secondary);
  text-decoration: none;
}

.back-link:hover {
  color: var(--text-primary);
}

.auth-title {
  font-family: var(--font-mono);
  font-size: 1.25rem;
  letter-spacing: 0.1em;
}

.auth-footer {
  margin-top: 1.75rem;
  padding-top: 1.25rem;
  border-top: 1px solid var(--border-subtle);
  display: flex;
  justify-content: space-between;
  font-size: 0.85rem;
  color: var(--text-secondary);
}

.switch-link {
  font-family: var(--font-mono);
  color: var(--text-primary);
  text-decoration: underline;
}
</style>
