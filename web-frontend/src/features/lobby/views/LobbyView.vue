<script setup lang="ts">
import { useAuthStore } from '@/shared/stores/auth'
import PageLayout from '@/shared/layouts/PageLayout.vue'
import LobbyWelcome from '../components/LobbyWelcome.vue'
import LobbyNavGrid from '../components/LobbyNavGrid.vue'
import LobbyAccountBar from '../components/LobbyAccountBar.vue'

const authStore = useAuthStore()
</script>

<template>
  <PageLayout title="LOBBY" :back-to="null">
    <template #actions>
      <LobbyAccountBar />
    </template>

    <LobbyWelcome v-if="authStore.user" :user="authStore.user" />
    <LobbyNavGrid />
  </PageLayout>
</template>
