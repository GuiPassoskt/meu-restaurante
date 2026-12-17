<template>
  <q-layout view="hHh lpR fFf" class="restaurant-layout">
    <q-page-container>
      <router-view />
    </q-page-container>
    <q-page-sticky
      v-if="showFloatingCart"
      position="bottom-right"
      :offset="[18, 18]"
    >
      <q-btn
        round
        color="primary"
        icon="mdi-cart"
        size="18px"
        class="floating-cart"
        :aria-label="`Abrir carrinho com ${cartCount} ${cartCount === 1 ? 'item' : 'itens'}`"
        @click="openCart"
      >
        <q-badge floating color="secondary" text-color="dark">{{
          cartCount
        }}</q-badge>
      </q-btn>
    </q-page-sticky>
  </q-layout>
</template>

<script setup>
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import useCart from '@/composables/useCart'
import useRestaurantRoutes from '@/composables/useRestaurantRoutes'

const router = useRouter()
const route = useRoute()
const { restaurantRoute, restaurantSlug } = useRestaurantRoutes()
const { cart, cartId } = useCart(restaurantSlug)
const cartCount = computed(() =>
  cart.value.reduce((sum, item) => sum + item.quantity, 0)
)
const showFloatingCart = computed(
  () =>
    cartCount.value > 0 &&
    ![
      'cart',
      'restaurant-cart',
      'order-tracking',
      'restaurant-order-tracking'
    ].includes(route.name)
)

function openCart() {
  router.push(restaurantRoute('cart', { cartId: cartId.value }))
}
</script>
