<template>
  <q-page class="menu-page">
    <header class="menu-header">
      <q-btn
        flat
        round
        icon="mdi-arrow-left"
        aria-label="Voltar"
        :to="restaurantRoute('home')"
      />
      <div class="menu-brand">
        <span class="menu-brand-mark">
          <q-icon name="mdi-silverware-fork-knife" />
        </span>
        <span class="menu-brand-copy">
          <strong>{{ restaurant?.name || 'Meu Restaurante' }}</strong>
          <small>
            <q-icon name="mdi-moped" />
            Entrega em {{ restaurant?.delivery_min_minutes || 20 }}–{{
              restaurant?.delivery_max_minutes || 60
            }}
            min
          </small>
        </span>
      </div>
      <q-btn
        flat
        rounded
        no-caps
        color="primary"
        icon="mdi-information-outline"
        label="Informações"
        class="menu-info-button"
        aria-label="Informações do restaurante"
        aria-haspopup="dialog"
        @click="restaurantInfoOpen = true"
      />
      <q-btn
        unelevated
        rounded
        no-caps
        color="primary"
        icon="mdi-cart-outline"
        label="Sacola"
        :to="restaurantRoute('cart', { cartId })"
        class="menu-cart-button"
        aria-label="Abrir sacola"
      >
        <q-badge v-if="cartCount" floating color="dark">{{
          cartCount
        }}</q-badge>
      </q-btn>
    </header>

    <nav class="category-nav" aria-label="Categorias do cardápio">
      <q-btn
        v-for="category in categories"
        :key="category.id"
        flat
        no-caps
        :label="category.name"
        :class="{ active: activeCategory === category.id }"
        @click="scrollToCategory(category.id)"
      />
    </nav>

    <div class="menu-content">
      <section class="menu-intro">
        <div>
          <span class="menu-intro-eyebrow">COMIDA DE VERDADE</span>
          <h1>O que vai ser hoje?</h1>
          <p>Escolha seu prato favorito e toque para ver os detalhes.</p>
        </div>
        <div class="menu-intro-promise">
          <q-icon name="mdi-heart-outline" />
          <span>Feito com carinho, servido quentinho</span>
        </div>
      </section>

      <q-inner-loading :showing="loading" />
      <section v-if="!loading && !categories.length" class="empty-menu">
        <q-icon name="mdi-silverware-fork-knife" size="52px" />
        <h2>Cardápio sendo atualizado</h2>
        <p
          >Os produtos estarão disponíveis em breve. Tente novamente mais
          tarde.</p
        >
      </section>
      <section
        v-for="category in categories"
        :id="`category-${category.id}`"
        :key="category.id"
        class="category-section"
      >
        <div class="category-heading">
          <div>
            <span class="category-eyebrow">FEITO NA HORA</span>
            <h2>{{ category.name }}</h2>
          </div>
          <span class="category-count">
            {{ productsFor(category.id).length }}
            {{ productsFor(category.id).length === 1 ? 'opção' : 'opções' }}
          </span>
        </div>
        <div class="product-grid">
          <article
            v-for="product in productsFor(category.id)"
            :key="product.id"
            class="product-card"
            :class="{ unavailable: !product.available }"
          >
            <button
              type="button"
              class="product-card-details"
              :aria-label="`Ver detalhes de ${product.name}`"
              aria-haspopup="dialog"
              @click="openProduct(product)"
            >
              <div
                class="product-image"
                :class="{ 'product-image-empty': !product.image_url }"
              >
                <q-img
                  :src="product.image_url || '/restaurant-hero.svg'"
                  :alt="product.name"
                  fit="cover"
                  :ratio="16 / 10"
                />
                <q-chip
                  v-if="!product.available"
                  dense
                  class="product-unavailable-chip"
                >
                  Indisponível
                </q-chip>
                <span
                  v-if="!product.image_url"
                  class="illustrative-image-label"
                >
                  Imagem ilustrativa
                </span>
                <span class="product-image-hint">
                  <q-icon name="mdi-magnify-plus-outline" />
                  Ver detalhes
                </span>
              </div>
              <div class="product-info">
                <h3>{{ product.name }}</h3>
                <p>{{ product.description }}</p>
                <span class="product-detail-link">
                  Conhecer o prato
                  <q-icon name="mdi-arrow-right" />
                </span>
              </div>
            </button>
            <div class="product-footer">
              <strong>{{ formatPrice(product.price) }}</strong>
              <q-btn
                v-if="product.available"
                unelevated
                rounded
                no-caps
                color="primary"
                icon-right="mdi-plus"
                label="Adicionar"
                class="product-add-button"
                @click="addProduct(product)"
              />
              <span v-else class="product-unavailable-label">
                Indisponível
              </span>
            </div>
          </article>
        </div>
      </section>
    </div>

    <q-dialog v-model="detailsOpen" aria-labelledby="product-dialog-title">
      <q-card v-if="selectedProduct" class="product-detail-card">
        <div class="product-detail-image">
          <q-img
            :src="selectedProduct.image_url || '/restaurant-hero.svg'"
            :alt="selectedProduct.name"
            fit="cover"
          />
          <span
            v-if="!selectedProduct.image_url"
            class="illustrative-image-label detail-image-label"
          >
            Imagem ilustrativa
          </span>
          <q-btn
            round
            unelevated
            icon="mdi-close"
            aria-label="Fechar detalhes do produto"
            class="product-detail-close"
            @click="detailsOpen = false"
          />
          <q-chip
            v-if="selectedProduct.available"
            dense
            class="product-detail-status"
          >
            Preparado na hora
          </q-chip>
          <q-chip v-else dense class="product-detail-status unavailable-status">
            Indisponível no momento
          </q-chip>
        </div>

        <q-card-section class="product-detail-content">
          <span class="product-detail-category">
            {{ categoryName(selectedProduct.category_id) }}
          </span>
          <div class="product-detail-title-row">
            <h2 id="product-dialog-title">{{ selectedProduct.name }}</h2>
            <strong>{{ formatPrice(selectedProduct.price) }}</strong>
          </div>
          <p class="product-detail-description">
            {{
              selectedProduct.description || 'Um prato preparado com carinho.'
            }}
          </p>

          <div class="product-detail-note">
            <q-icon name="mdi-comment-edit-outline" />
            <span>
              Quer deixar um pedido especial? Você pode informar no campo
              Observações ao finalizar a compra.
            </span>
          </div>

          <div class="product-detail-actions">
            <div class="detail-quantity-control" aria-label="Quantidade">
              <q-btn
                flat
                round
                dense
                icon="mdi-minus"
                aria-label="Diminuir quantidade"
                :disable="detailQuantity <= 1"
                @click="detailQuantity -= 1"
              />
              <strong aria-live="polite">{{ detailQuantity }}</strong>
              <q-btn
                flat
                round
                dense
                icon="mdi-plus"
                aria-label="Aumentar quantidade"
                @click="detailQuantity += 1"
              />
            </div>
            <q-btn
              unelevated
              rounded
              no-caps
              color="primary"
              icon-right="mdi-cart-plus"
              :label="`Adicionar · ${formatPrice(detailTotal)}`"
              class="product-detail-add"
              :disable="!selectedProduct.available"
              :loading="addingDetails"
              @click="addProductDetails"
            />
          </div>
        </q-card-section>
      </q-card>
    </q-dialog>

    <q-dialog
      v-model="restaurantInfoOpen"
      aria-labelledby="restaurant-info-title"
    >
      <q-card class="restaurant-info-dialog">
        <q-card-section class="restaurant-info-header">
          <div class="restaurant-info-header-main">
            <span class="restaurant-info-header-icon">
              <q-icon name="mdi-storefront-outline" />
            </span>
            <div class="restaurant-info-title">
              <span>Informações</span>
              <h2 id="restaurant-info-title">
                {{ restaurant?.name || 'Meu Restaurante' }}
              </h2>
            </div>
          </div>
          <q-btn
            flat
            round
            dense
            icon="mdi-close"
            aria-label="Fechar informações do restaurante"
            class="restaurant-info-close"
            @click="restaurantInfoOpen = false"
          />
          <div
            class="restaurant-info-status"
            :class="{ 'is-closed': restaurant?.is_open === false }"
          >
            <span />
            {{ restaurant?.is_open === false ? 'Fechado' : 'Aberto agora' }}
          </div>
        </q-card-section>

        <q-card-section class="restaurant-info-body">
          <p v-if="restaurant?.description" class="restaurant-info-description">
            {{ restaurant.description }}
          </p>

          <a
            v-if="restaurant?.address"
            class="restaurant-info-address"
            :href="restaurantMapLink"
            target="_blank"
            rel="noopener noreferrer"
          >
            <span class="restaurant-info-item-icon">
              <q-icon name="mdi-map-marker-outline" />
            </span>
            <span class="restaurant-info-address-copy">
              <small>Endereço</small>
              <strong>{{ restaurant.address }}</strong>
            </span>
            <span class="restaurant-info-map-link">
              Ver no mapa
              <q-icon name="mdi-open-in-new" />
            </span>
          </a>
          <div v-else class="restaurant-info-address is-unavailable">
            <span class="restaurant-info-item-icon">
              <q-icon name="mdi-map-marker-outline" />
            </span>
            <span class="restaurant-info-address-copy">
              <small>Endereço</small>
              <strong>Não informado</strong>
            </span>
          </div>

          <section class="restaurant-info-services">
            <span class="restaurant-info-section-title">Tipos de serviço</span>
            <div class="restaurant-info-service-grid">
              <div class="restaurant-info-service">
                <span class="restaurant-info-item-icon is-orange">
                  <q-icon name="mdi-moped-outline" />
                </span>
                <span>
                  <small>Delivery</small>
                  <strong>
                    {{ restaurant?.delivery_min_minutes || 20 }}–{{
                      restaurant?.delivery_max_minutes || 60
                    }}
                    min
                  </strong>
                </span>
              </div>
              <div class="restaurant-info-service">
                <span class="restaurant-info-item-icon is-green">
                  <q-icon name="mdi-storefront-outline" />
                </span>
                <span>
                  <small>Retirada</small>
                  <strong>No local</strong>
                </span>
              </div>
            </div>
          </section>

          <a
            v-if="restaurant?.phone"
            class="restaurant-info-contact"
            :href="restaurantWhatsappUrl"
            target="_blank"
            rel="noopener noreferrer"
          >
            <span class="restaurant-info-item-icon is-green">
              <q-icon name="mdi-whatsapp" />
            </span>
            <span>
              <small>WhatsApp para pedidos</small>
              <strong>{{ restaurant.phone }}</strong>
            </span>
            <q-icon name="mdi-open-in-new" />
          </a>
        </q-card-section>
      </q-card>
    </q-dialog>
  </q-page>
</template>

<script setup>
import { computed, ref, watch } from 'vue'
import { useMeta, useQuasar } from 'quasar'
import useRestaurant from '@/composables/useRestaurant'
import useCart from '@/composables/useCart'
import useRestaurantRoutes from '@/composables/useRestaurantRoutes'

const $q = useQuasar()
const { restaurant, categories, products, loading, loadRestaurant } =
  useRestaurant()
const { restaurantRoute, restaurantSlug } = useRestaurantRoutes()
const { add, cart, cartId } = useCart(restaurantSlug)
useMeta(() => ({ title: restaurant.value?.name || 'Meu Restaurante' }))
const activeCategory = ref(null)
const restaurantInfoOpen = ref(false)
const detailsOpen = ref(false)
const selectedProduct = ref(null)
const detailQuantity = ref(1)
const addingDetails = ref(false)
const cartCount = computed(() =>
  cart.value.reduce((sum, item) => sum + item.quantity, 0)
)
const detailTotal = computed(
  () => Number(selectedProduct.value?.price || 0) * detailQuantity.value
)
const restaurantMapLink = computed(() => {
  const address = restaurant.value?.address?.trim()
  return address
    ? `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(address)}`
    : ''
})
const restaurantWhatsappUrl = computed(() => {
  const phone = String(restaurant.value?.phone || '').replace(/\D/g, '')
  if (!phone) return ''
  return `https://wa.me/${phone.length <= 11 ? `55${phone}` : phone}`
})

function productsFor(categoryId) {
  return products.value.filter(product => product.category_id === categoryId)
}

function categoryName(categoryId) {
  return categories.value.find(category => category.id === categoryId)?.name
}

function openProduct(product) {
  selectedProduct.value = product
  detailQuantity.value = 1
  detailsOpen.value = true
}

function scrollToCategory(categoryId) {
  activeCategory.value = categoryId
  document
    .getElementById(`category-${categoryId}`)
    ?.scrollIntoView({ behavior: 'smooth' })
}

function formatPrice(value) {
  return new Intl.NumberFormat('pt-BR', {
    style: 'currency',
    currency: 'BRL'
  }).format(value)
}

async function addProduct(product, quantity = 1) {
  try {
    await add(product, quantity)
    $q.notify({
      type: 'positive',
      message: `${quantity > 1 ? `${quantity}x ` : ''}${product.name} adicionado à sacola`
    })
    return true
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível adicionar o produto.'
    })
    return false
  }
}

async function addProductDetails() {
  if (!selectedProduct.value) return
  addingDetails.value = true
  try {
    const added = await addProduct(selectedProduct.value, detailQuantity.value)
    if (added) detailsOpen.value = false
  } finally {
    addingDetails.value = false
  }
}

async function loadStoreMenu(slug) {
  try {
    await loadRestaurant(slug || 'sabores-da-li')
    activeCategory.value = categories.value[0]?.id || null
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível carregar o cardápio.'
    })
  }
}

watch(restaurantSlug, loadStoreMenu, { immediate: true })
</script>
