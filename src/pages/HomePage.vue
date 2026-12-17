<template>
  <q-page class="home-page">
    <section class="home-hero">
      <header class="home-nav">
        <router-link
          :to="restaurantRoute('home')"
          class="home-brand"
          :aria-label="`${restaurant?.name || 'Meu Restaurante'} - início`"
        >
          <span class="home-brand-mark">
            <q-icon name="mdi-silverware-fork-knife" />
          </span>
          <span class="home-brand-copy">
            <strong>{{ restaurant?.name || 'Meu Restaurante' }}</strong>
            <small>COMIDA DE VERDADE</small>
          </span>
        </router-link>

        <div class="home-nav-actions">
          <div class="open-status">
            <span :class="{ 'is-closed': restaurant?.is_open === false }" />
            {{
              restaurant?.is_open === false ? 'Fechado agora' : 'Aberto agora'
            }}
          </div>
          <q-btn
            unelevated
            rounded
            color="white"
            text-color="primary"
            label="Fazer pedido"
            icon-right="mdi-arrow-top-right"
            :to="restaurantRoute('menu')"
            class="nav-order-button"
          />
        </div>
      </header>

      <main class="hero-content">
        <section class="hero-copy">
          <div class="hero-eyebrow">
            <span />
            FEITO COM CARINHO, SERVIDO COM SABOR
          </div>
          <h1>O sabor de casa,<br /><em>do jeitinho que você gosta.</em></h1>
          <p>
            {{
              restaurant?.description ||
              'Pratos fresquinhos e cheios de afeto, preparados na hora para deixar seu dia mais gostoso.'
            }}
          </p>

          <div class="hero-actions">
            <q-btn
              unelevated
              rounded
              color="primary"
              label="Explorar o cardápio"
              icon-right="mdi-arrow-right"
              :to="restaurantRoute('menu')"
              class="hero-menu-button"
            />
            <a class="hero-secondary-link" href="#home-services">
              Conheça a casa
              <q-icon name="mdi-chevron-down" />
            </a>
          </div>

          <div class="hero-highlights">
            <div class="hero-highlight">
              <span class="highlight-icon"
                ><q-icon name="mdi-clock-fast"
              /></span>
              <span
                ><strong
                  >{{ restaurant?.delivery_min_minutes || 20 }}–{{
                    restaurant?.delivery_max_minutes || 60
                  }}
                  min</strong
                ><small>tempo estimado</small></span
              >
            </div>
            <div class="highlight-divider" />
            <div class="hero-highlight">
              <span class="highlight-icon"
                ><q-icon name="mdi-heart-outline"
              /></span>
              <span
                ><strong>Feito na hora</strong
                ><small>com sabor de casa</small></span
              >
            </div>
          </div>
        </section>

        <div class="hero-visual">
          <div class="visual-glow" />
          <div class="visual-ring visual-ring-outer" />
          <div class="visual-ring visual-ring-inner" />
          <img
            class="hero-dish"
            src="/restaurant-hero.svg"
            alt="Prato caseiro preparado com ingredientes frescos"
          />
          <div class="dish-label dish-label-top">
            <q-icon name="mdi-leaf" />
            <span>Ingredientes fresquinhos</span>
          </div>
          <div class="dish-label dish-label-bottom">
            <q-icon name="mdi-star-four-points" />
            <span>Um carinho em cada prato</span>
          </div>
        </div>
      </main>
      <div class="hero-bottom-fade" />
    </section>

    <section id="home-services" class="home-services">
      <article class="service-card">
        <span class="service-icon"><q-icon name="mdi-moped-outline" /></span>
        <div>
          <strong>Receba em casa</strong>
          <p>Seu pedido chega quentinho e preparado na hora.</p>
        </div>
        <q-icon class="service-arrow" name="mdi-arrow-up-right" />
      </article>
      <article class="service-card">
        <span class="service-icon"
          ><q-icon name="mdi-storefront-outline"
        /></span>
        <div>
          <strong>Prefere retirar?</strong>
          <p>Faça seu pedido online e passe para buscar.</p>
        </div>
        <q-icon class="service-arrow" name="mdi-arrow-up-right" />
      </article>
      <a
        class="service-card location-service"
        :href="mapLink"
        target="_blank"
        rel="noopener noreferrer"
      >
        <span class="service-icon"
          ><q-icon name="mdi-map-marker-outline"
        /></span>
        <div>
          <strong>Venha nos visitar</strong>
          <p>{{
            restaurant?.address || 'Consulte o endereço com o restaurante'
          }}</p>
        </div>
        <q-icon class="service-arrow" name="mdi-arrow-up-right" />
      </a>
    </section>
  </q-page>
</template>

<script setup>
import { computed, watch } from 'vue'
import { useMeta, useQuasar } from 'quasar'
import useRestaurant from '@/composables/useRestaurant'
import useRestaurantRoutes from '@/composables/useRestaurantRoutes'

const $q = useQuasar()
const { restaurant, loadRestaurant } = useRestaurant()
const { restaurantRoute, restaurantSlug } = useRestaurantRoutes()
useMeta(() => ({ title: restaurant.value?.name || 'Meu Restaurante' }))
const mapLink = computed(() => {
  const address =
    restaurant.value?.address || 'R. Maria Beatriz, 191, Belo Horizonte'
  return `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(address)}`
})

watch(
  restaurantSlug,
  slug => {
    loadRestaurant(slug || 'sabores-da-li').catch(error => {
      $q.notify({
        type: 'negative',
        message: error.message || 'Não foi possível carregar o restaurante.'
      })
    })
  },
  { immediate: true }
)
</script>
