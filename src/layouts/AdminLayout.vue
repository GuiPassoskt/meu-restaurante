<template>
  <q-layout view="hHh lpR fFf" class="admin-layout">
    <q-header class="admin-header">
      <q-toolbar class="admin-toolbar">
        <router-link :to="{ name: 'admin-products' }" class="admin-brand">
          <span class="admin-brand-mark">
            <q-icon name="mdi-silverware-fork-knife" />
          </span>
          <span>
            <strong>{{ restaurant?.name || 'Painel do restaurante' }}</strong>
            <small>GERENCIAMENTO DO CARDÁPIO</small>
          </span>
        </router-link>

        <q-space />

        <q-btn
          v-if="restaurant?.slug"
          flat
          no-caps
          icon="mdi-open-in-new"
          label="Ver vitrine"
          :to="{
            name: 'restaurant-home',
            params: { restaurantSlug: restaurant.slug }
          }"
          target="_blank"
          class="admin-header-store"
        />
        <q-btn
          flat
          round
          icon="mdi-logout"
          aria-label="Sair da conta"
          @click="handleLogout"
        >
          <q-tooltip>Sair</q-tooltip>
        </q-btn>
      </q-toolbar>
    </q-header>

    <q-page-container>
      <div class="admin-workspace">
        <aside class="admin-sidebar">
          <div class="admin-sidebar-label">GERENCIAR</div>
          <q-list class="admin-nav-list">
            <q-item
              v-for="item in navItems"
              :key="item.name"
              clickable
              v-ripple
              :to="{ name: item.name }"
              :active="route.name === item.name"
              active-class="admin-nav-active"
              class="admin-nav-item"
            >
              <q-item-section avatar>
                <q-icon :name="item.icon" />
              </q-item-section>
              <q-item-section>{{ item.label }}</q-item-section>
              <q-item-section side>
                <q-icon name="mdi-chevron-right" size="17px" />
              </q-item-section>
            </q-item>
          </q-list>

          <div v-if="restaurant?.slug" class="admin-share-card">
            <span class="admin-share-icon">
              <q-icon name="mdi-link-variant" />
            </span>
            <strong>Seu link público</strong>
            <span class="admin-share-url">{{ publicUrl }}</span>
            <q-btn
              unelevated
              no-caps
              color="primary"
              icon="mdi-content-copy"
              label="Copiar link"
              class="full-width"
              @click="copyStoreLink"
            />
          </div>

          <div class="admin-account">
            <q-avatar
              color="orange-1"
              text-color="primary"
              icon="mdi-account"
            />
            <div class="admin-account-copy">
              <strong>{{
                user?.user_metadata?.full_name || 'Administrador'
              }}</strong>
              <small>{{ user?.email }}</small>
            </div>
          </div>
        </aside>

        <main class="admin-main">
          <router-view />
        </main>
      </div>
    </q-page-container>
  </q-layout>
</template>

<script setup>
import { computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useQuasar, copyToClipboard } from 'quasar'
import useAuth from '@/composables/useAuth'
import useAdminRestaurant from '@/composables/useAdminRestaurant'

const route = useRoute()
const router = useRouter()
const $q = useQuasar()
const { user, logout } = useAuth()
const { restaurant, loadRestaurant } = useAdminRestaurant()
const navItems = [
  { name: 'admin-products', label: 'Produtos', icon: 'mdi-food-variant' },
  { name: 'admin-categories', label: 'Categorias', icon: 'mdi-shape-outline' },
  {
    name: 'admin-settings',
    label: 'Restaurante',
    icon: 'mdi-storefront-outline'
  }
]
const publicUrl = computed(() =>
  restaurant.value?.slug
    ? `${window.location.origin}/r/${restaurant.value.slug}`
    : ''
)

async function copyStoreLink() {
  try {
    await copyToClipboard(publicUrl.value)
    $q.notify({ type: 'positive', message: 'Link do restaurante copiado.' })
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível copiar o link.'
    })
  }
}

async function handleLogout() {
  try {
    await logout()
    await router.replace({ name: 'admin-login' })
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível encerrar a sessão.'
    })
  }
}

onMounted(() => {
  loadRestaurant().catch(error => {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível carregar o restaurante.'
    })
  })
})
</script>
