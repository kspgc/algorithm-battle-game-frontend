<script setup lang="ts">
import AuthCardLayout from '../components/AuthCardLayout.vue'
import RegisterForm from '../components/RegisterForm.vue'
</script>

<template>
  <AuthCardLayout
    title="REGISTER"
    footer-prompt="已經有帳號？"
    footer-link-text="返回登入 (LOGIN)"
    footer-link-to="/login"
  >
    <RegisterForm />
  </AuthCardLayout>
</template>
