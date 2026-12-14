<script setup lang="ts">
interface Props {
  title: string
  subtitle?: string
  footerPrompt: string
  footerLinkText: string
  footerLinkTo: string
}

defineProps<Props>()
</script>

<template>
  <main class="auth-container">
    <div class="auth-box">
      <nav class="auth-nav">
        <RouterLink to="/" class="back-link">← HOME</RouterLink>
      </nav>

      <header class="auth-header">
        <h1 class="auth-title">{{ title }}</h1>
        <p v-if="subtitle" class="auth-subtitle">{{ subtitle }}</p>
      </header>

      <div class="auth-body">
        <slot />
      </div>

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
  padding: 1.5rem;
}

.auth-box {
  width: 100%;
  max-width: 400px;
  padding: 2.5rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
}

.auth-nav {
  margin-bottom: 1.75rem;
}

.back-link {
  display: inline-block;
  font-family: var(--font-mono);
  font-size: 0.75rem;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
  text-decoration: none;
  padding-bottom: 2px;
  border-bottom: 1px solid transparent;
  transition: color 0.15s ease, border-color 0.15s ease;
}

.back-link:hover {
  color: var(--text-primary);
  border-bottom-color: var(--text-primary);
}

.auth-header {
  margin-bottom: 2rem;
}

.auth-title {
  font-family: var(--font-mono);
  font-size: 1.4rem;
  font-weight: 600;
  letter-spacing: 0.08em;
  color: var(--text-primary);
  margin: 0;
}

.auth-subtitle {
  font-size: 0.85rem;
  color: var(--text-secondary);
  margin: 0.5rem 0 0 0;
}

.auth-footer {
  margin-top: 2rem;
  display: flex;
  justify-content: flex-start;
  align-items: center;
  gap: 0.5rem;
  font-size: 0.85rem;
  color: var(--text-secondary);
}

.switch-link {
  color: var(--text-primary);
  font-weight: 500;
  text-decoration: none;
  padding-bottom: 1px;
  border-bottom: 1px solid var(--text-secondary);
  transition: border-color 0.15s ease, opacity 0.15s ease;
}

.switch-link:hover {
  border-bottom-color: var(--text-primary);
  opacity: 0.8;
}
</style>
