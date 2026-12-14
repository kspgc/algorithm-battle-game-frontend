<script setup lang="ts">
import AuthCardLayout from '../components/AuthCardLayout.vue'
import LoginForm from '../components/LoginForm.vue'
</script>

<template>
  <AuthCardLayout
    title="LOGIN"
    footer-prompt="還沒有帳號？"
    footer-link-text="前往註冊 (REGISTER)"
    footer-link-to="/register"
  >
    <LoginForm />
  </AuthCardLayout>
</template>
