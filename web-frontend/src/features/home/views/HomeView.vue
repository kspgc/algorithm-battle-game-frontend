<script setup lang="ts">
import { useRouter } from 'vue-router'

const router = useRouter()

const handleLoginClick = () => {
  router.push('/login')
}
</script>

<template>
  <main class="home-container">
    <div class="hero-box">

      <p class="club-tag">KSPGC // KS PROGRAMMING CLUB</p>

      <h1 class="game-title">Algorithm Battle Game</h1>

      <div class="action-group">
        <button type="button" class="btn-login" @click="handleLoginClick">
          LOGIN
        </button>
      </div>
      
    </div>
  </main>
</template>

<style scoped>
.home-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem;
  background-color: var(--bg-primary);
}

.hero-box {
  width: 100%;
  max-width: 640px;
  padding: 3.5rem 2.5rem;
  border: 1px solid var(--border-subtle);
  background-color: var(--bg-secondary);
  text-align: center;
}

.club-tag {
  font-family: var(--font-mono);
  font-size: 0.85rem;
  letter-spacing: 0.15em;
  color: var(--text-secondary);
  margin-bottom: 1.25rem;
}

.game-title {
  font-family: var(--font-mono);
  font-size: clamp(1.75rem, 4vw, 2.5rem);
  font-weight: 700;
  letter-spacing: -0.02em;
  color: var(--text-primary);
  margin-bottom: 2.5rem;
}

.action-group {
  display: flex;
  justify-content: center;
}

.btn-login {
  font-family: var(--font-mono);
  font-size: 0.95rem;
  font-weight: 600;
  letter-spacing: 0.1em;
  padding: 0.85rem 2.75rem;
  background-color: var(--text-primary);
  color: var(--bg-primary);
  border: 1px solid var(--text-primary);
  cursor: pointer;
  transition: background-color 0.15s ease, color 0.15s ease;
}

.btn-login:hover {
  background-color: transparent;
  color: var(--text-primary);
}
</style>
