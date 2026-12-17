<template>
  <q-page class="tracking-page">
    <header class="tracking-header">
      <div class="tracking-header-inner">
        <q-btn
          flat
          round
          icon="mdi-arrow-left"
          aria-label="Voltar ao cardápio"
          :to="restaurantRoute('menu')"
        />
        <div class="tracking-brand">
          <span class="tracking-brand-mark">
            <q-icon name="mdi-silverware-fork-knife" />
          </span>
          <span>
            <strong>{{ order?.restaurant_name || 'Meu Restaurante' }}</strong>
            <small>Acompanhamento do pedido</small>
          </span>
        </div>
        <q-btn
          v-if="supportUrl"
          outline
          rounded
          no-caps
          color="positive"
          icon="mdi-whatsapp"
          label="WhatsApp"
          class="tracking-contact-button"
          :href="supportUrl"
          target="_blank"
          rel="noopener noreferrer"
        />
      </div>
    </header>

    <div v-if="loading && !order" class="tracking-loading">
      <q-spinner color="primary" size="38px" />
      <strong>Buscando seu pedido...</strong>
      <span>Isso pode levar alguns segundos.</span>
    </div>

    <section v-else-if="errorMessage" class="tracking-empty">
      <span class="tracking-empty-icon">
        <q-icon name="mdi-package-variant-closed" />
      </span>
      <span class="tracking-eyebrow">RASTREAMENTO DO PEDIDO</span>
      <h1>Não encontramos seu pedido</h1>
      <p>{{ errorMessage }}</p>
      <div class="tracking-empty-actions">
        <q-btn
          unelevated
          rounded
          no-caps
          color="primary"
          label="Tentar novamente"
          icon="mdi-refresh"
          :loading="loading"
          @click="loadTracking()"
        />
        <q-btn
          flat
          rounded
          no-caps
          color="primary"
          label="Voltar ao cardápio"
          :to="restaurantRoute('menu')"
        />
      </div>
    </section>

    <div v-else-if="order" class="tracking-content">
      <div class="tracking-layout">
        <section class="tracking-status-card">
          <div class="tracking-status-heading">
            <div>
              <span class="tracking-eyebrow">RASTREAMENTO DO PEDIDO</span>
              <h1>{{ statusTitle }}</h1>
              <p>{{ statusMessage }}</p>
            </div>
            <q-btn
              outline
              rounded
              no-caps
              color="primary"
              icon="mdi-refresh"
              label="Atualizar"
              :loading="loading"
              class="tracking-refresh-button"
              @click="loadTracking({ preserve: true })"
            />
          </div>

          <div class="tracking-order-meta">
            <span>Pedido #{{ shortOrderNumber }}</span>
            <span v-if="formattedCreatedAt">{{ formattedCreatedAt }}</span>
          </div>

          <q-banner v-if="refreshError" rounded class="tracking-refresh-error">
            <template #avatar>
              <q-icon name="mdi-alert-circle-outline" color="negative" />
            </template>
            {{ refreshError }}
          </q-banner>

          <div v-if="isCancelled" class="tracking-cancelled">
            <q-icon name="mdi-close-circle-outline" />
            <div>
              <strong>Este pedido foi cancelado</strong>
              <p>Entre em contato com o restaurante se precisar de ajuda.</p>
            </div>
          </div>

          <ol v-else class="tracking-steps" aria-label="Etapas do pedido">
            <li
              v-for="(step, index) in trackingSteps"
              :key="step.key"
              class="tracking-step"
              :class="stepState(index)"
              :aria-current="
                stepState(index) === 'is-current' ? 'step' : undefined
              "
            >
              <span class="tracking-step-indicator">
                <q-icon
                  :name="index < currentStepIndex ? 'mdi-check' : step.icon"
                />
              </span>
              <div class="tracking-step-copy">
                <strong>{{ step.label }}</strong>
                <small v-if="index === currentStepIndex">Etapa atual</small>
              </div>
            </li>
          </ol>

          <div class="tracking-estimate">
            <span class="tracking-estimate-icon">
              <q-icon
                :name="
                  order.delivery_type === 'delivery'
                    ? 'mdi-clock-outline'
                    : 'mdi-storefront-outline'
                "
              />
            </span>
            <div>
              <strong>
                {{
                  order.delivery_type === 'delivery'
                    ? 'Previsão de entrega'
                    : 'Retirada no local'
                }}
              </strong>
              <span>
                {{ estimateLabel }}
              </span>
            </div>
          </div>
        </section>

        <aside class="tracking-summary-card">
          <div class="tracking-summary-heading">
            <span class="tracking-summary-icon">
              <q-icon name="mdi-receipt-text-outline" />
            </span>
            <div>
              <span>DETALHES</span>
              <h2>Resumo do pedido</h2>
            </div>
          </div>

          <ul v-if="orderItems.length" class="tracking-order-items">
            <li
              v-for="(item, index) in orderItems"
              :key="`${item.name}-${index}`"
            >
              <span class="tracking-item-quantity">{{ item.quantity }}×</span>
              <span class="tracking-item-name">{{ item.name }}</span>
              <strong>
                {{
                  formatPrice(Number(item.unit_price) * Number(item.quantity))
                }}
              </strong>
            </li>
          </ul>
          <p v-else class="tracking-no-items">
            Os itens deste pedido não estão disponíveis.
          </p>

          <div class="tracking-summary-totals">
            <div>
              <span>Subtotal</span>
              <strong>{{ formatPrice(order.subtotal) }}</strong>
            </div>
            <div>
              <span>Entrega</span>
              <strong>
                {{
                  Number(order.delivery_fee)
                    ? formatPrice(order.delivery_fee)
                    : 'A combinar'
                }}
              </strong>
            </div>
            <div class="tracking-grand-total">
              <span>Total do pedido</span>
              <strong>{{ formatPrice(order.total) }}</strong>
            </div>
          </div>

          <div class="tracking-summary-footer">
            <q-icon name="mdi-shield-check-outline" />
            <span>Seus dados pessoais não são exibidos nesta página.</span>
          </div>
        </aside>
      </div>

      <p class="tracking-footer-note">
        O status é atualizado pelo restaurante. Toque em “Atualizar” para
        consultar a informação mais recente.
      </p>
    </div>
  </q-page>
</template>

<script setup>
import { computed, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { useMeta } from 'quasar'
import { supabase } from '@/services/supabase'
import useRestaurantRoutes from '@/composables/useRestaurantRoutes'

const route = useRoute()
const { restaurantRoute } = useRestaurantRoutes()
const order = ref(null)
useMeta(() => ({
  title: order.value?.restaurant_name || 'Meu Restaurante'
}))
const loading = ref(false)
const errorMessage = ref('')
const refreshError = ref('')
const orderId = computed(() =>
  typeof route.query.order_id === 'string' ? route.query.order_id : ''
)
const normalizedStatus = computed(() =>
  String(order.value?.status || 'pending')
    .trim()
    .toLowerCase()
    .replace(/[\s-]+/g, '_')
)
const isCancelled = computed(() =>
  ['cancelled', 'canceled'].includes(normalizedStatus.value)
)
const trackingSteps = computed(() => {
  const steps = [
    {
      key: 'received',
      label: 'Pedido recebido',
      icon: 'mdi-receipt-text-outline'
    },
    { key: 'accepted', label: 'Confirmado', icon: 'mdi-check-circle-outline' },
    { key: 'preparing', label: 'Em preparo', icon: 'mdi-chef-hat' },
    { key: 'ready', label: 'Pronto', icon: 'mdi-food-takeout-box' }
  ]

  if (order.value?.delivery_type === 'delivery') {
    steps.push({ key: 'on_the_way', label: 'A caminho', icon: 'mdi-moped' })
  }

  steps.push({
    key: 'complete',
    label: order.value?.delivery_type === 'delivery' ? 'Entregue' : 'Retirado',
    icon:
      order.value?.delivery_type === 'delivery'
        ? 'mdi-home-check-outline'
        : 'mdi-storefront-outline'
  })

  return steps
})
const currentStepIndex = computed(() => {
  const statusToStep = {
    pending: 0,
    received: 0,
    created: 0,
    accepted: 1,
    confirmed: 1,
    preparing: 2,
    in_preparation: 2,
    ready: 3,
    prepared: 3,
    on_the_way: order.value?.delivery_type === 'delivery' ? 4 : 3,
    out_for_delivery: 4,
    delivered: order.value?.delivery_type === 'delivery' ? 5 : 4,
    completed: order.value?.delivery_type === 'delivery' ? 5 : 4
  }

  return statusToStep[normalizedStatus.value] ?? 0
})
const statusTitle = computed(() =>
  isCancelled.value
    ? 'Pedido cancelado'
    : trackingSteps.value[currentStepIndex.value]?.label ||
      'Acompanhando seu pedido'
)
const statusMessage = computed(() => {
  if (isCancelled.value) {
    return 'Entre em contato com o restaurante se precisar de ajuda.'
  }

  const messages = {
    pending: 'Seu pedido foi recebido e aguarda a confirmação do restaurante.',
    received: 'Seu pedido foi recebido e aguarda a confirmação do restaurante.',
    created: 'Seu pedido foi recebido e aguarda a confirmação do restaurante.',
    accepted: 'O restaurante confirmou seu pedido. Obrigado pela preferência!',
    confirmed: 'O restaurante confirmou seu pedido. Obrigado pela preferência!',
    preparing: 'A cozinha está preparando seu pedido com carinho.',
    in_preparation: 'A cozinha está preparando seu pedido com carinho.',
    ready:
      order.value?.delivery_type === 'delivery'
        ? 'Seu pedido está pronto e será encaminhado em breve.'
        : 'Seu pedido está pronto para retirada no restaurante.',
    prepared:
      order.value?.delivery_type === 'delivery'
        ? 'Seu pedido está pronto e será encaminhado em breve.'
        : 'Seu pedido está pronto para retirada no restaurante.',
    on_the_way: 'Seu pedido saiu para entrega. Ele chegará em breve!',
    out_for_delivery: 'Seu pedido saiu para entrega. Ele chegará em breve!',
    delivered: 'Seu pedido foi concluído. Bom apetite!',
    completed: 'Seu pedido foi concluído. Bom apetite!'
  }

  return (
    messages[normalizedStatus.value] ||
    'Estamos consultando a atualização mais recente do restaurante.'
  )
})
const shortOrderNumber = computed(() =>
  order.value?.order_id?.slice(-8).toUpperCase()
)
const orderItems = computed(() =>
  Array.isArray(order.value?.items) ? order.value.items : []
)
const formattedCreatedAt = computed(() => {
  if (!order.value?.created_at) return ''
  const date = new Date(order.value.created_at)
  if (Number.isNaN(date.getTime())) return ''
  return new Intl.DateTimeFormat('pt-BR', {
    dateStyle: 'medium',
    timeStyle: 'short'
  }).format(date)
})
const estimateLabel = computed(() => {
  if (order.value?.delivery_type !== 'delivery') {
    return 'Você pode retirar assim que o pedido estiver pronto.'
  }

  const min = Number(order.value?.delivery_min_minutes)
  const max = Number(order.value?.delivery_max_minutes)
  if (min > 0 && max > 0) return `Entre ${min} e ${max} minutos`
  return 'O restaurante confirmará o prazo com você.'
})
const supportUrl = computed(() => {
  const phone = String(order.value?.restaurant_phone || '').replace(/\D/g, '')
  if (!phone) return ''
  const message = encodeURIComponent(
    `Olá! Gostaria de informações sobre meu pedido #${shortOrderNumber.value}.`
  )
  return `https://wa.me/${phone}?text=${message}`
})

function stepState(index) {
  if (index < currentStepIndex.value) return 'is-complete'
  if (index === currentStepIndex.value) return 'is-current'
  return 'is-upcoming'
}

function formatPrice(value) {
  return new Intl.NumberFormat('pt-BR', {
    style: 'currency',
    currency: 'BRL'
  }).format(Number(value) || 0)
}

async function loadTracking({ preserve = false } = {}) {
  const id = orderId.value.trim()
  const uuidPattern =
    /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i

  refreshError.value = ''
  errorMessage.value = ''

  if (!uuidPattern.test(id)) {
    order.value = null
    errorMessage.value = 'O link de rastreamento está inválido ou incompleto.'
    return
  }

  if (!supabase) {
    if (preserve && order.value) {
      refreshError.value = 'Configure a conexão com o Supabase para atualizar.'
    } else {
      order.value = null
      errorMessage.value = 'A consulta do pedido não está configurada.'
    }
    return
  }

  if (!preserve) order.value = null
  loading.value = true
  try {
    const { data, error } = await supabase.rpc('get_order_tracking', {
      p_order_id: id
    })
    if (error) throw error

    const result = Array.isArray(data) ? data[0] : data
    if (!result) {
      order.value = null
      errorMessage.value =
        'Não encontramos um pedido com este código. Confira o link e tente novamente.'
      return
    }

    order.value = result
  } catch (error) {
    const message =
      error.message || 'Não foi possível consultar o status do pedido.'
    if (preserve && order.value) {
      refreshError.value = message
    } else {
      order.value = null
      errorMessage.value = message
    }
  } finally {
    loading.value = false
  }
}

watch(orderId, () => loadTracking(), { immediate: true })
</script>
