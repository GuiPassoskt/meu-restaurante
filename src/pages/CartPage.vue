<template>
  <q-page class="cart-page">
    <header class="cart-header">
      <div class="cart-header-inner">
        <q-btn
          flat
          round
          icon="mdi-arrow-left"
          aria-label="Voltar ao cardápio"
          :to="restaurantRoute('menu')"
        />
        <div class="cart-header-title">
          <span>SEU PEDIDO</span>
          <strong>Sua sacola</strong>
        </div>
        <div class="cart-header-secure">
          <q-icon name="mdi-shield-check-outline" />
          <span>Compra segura</span>
        </div>
      </div>
    </header>

    <main v-if="!cart.length" class="empty-cart">
      <div class="empty-icon"
        ><q-icon name="mdi-cart-outline" size="54px"
      /></div>
      <span class="empty-kicker">SUA SACOLA</span>
      <h1>Ela está esperando por você</h1>
      <p>Escolha seus pratos favoritos e eles aparecerão aqui.</p>
      <q-btn
        unelevated
        rounded
        color="primary"
        icon="mdi-silverware-fork-knife"
        label="Explorar o cardápio"
        :to="restaurantRoute('menu')"
        class="empty-cart-action"
      />
    </main>

    <main v-else class="cart-content">
      <section class="cart-items-panel">
        <div class="cart-section-heading">
          <div class="section-number">01</div>
          <div>
            <h1>Revise seu pedido</h1>
            <p>Confira os itens antes de finalizar.</p>
          </div>
          <q-chip dense class="items-count">
            {{ cart.length }} {{ cart.length === 1 ? 'produto' : 'produtos' }}
          </q-chip>
        </div>

        <article v-for="item in cart" :key="item.id" class="cart-item">
          <div class="cart-item-thumb">
            <q-img v-if="item.image_url" :src="item.image_url" fit="cover" />
            <q-icon v-else name="mdi-silverware-fork-knife" size="26px" />
          </div>
          <div class="cart-item-info">
            <strong>{{ item.name }}</strong>
            <span>{{ formatPrice(item.price) }} <small>cada</small></span>
          </div>
          <div class="cart-item-actions">
            <strong class="item-line-total">
              {{ formatPrice(item.price * item.quantity) }}
            </strong>
            <div
              class="quantity-control"
              :aria-label="`Quantidade: ${item.quantity}`"
            >
              <q-btn
                flat
                round
                dense
                icon="mdi-minus"
                aria-label="Diminuir quantidade"
                @click="decrease(item.id)"
              />
              <strong>{{ item.quantity }}</strong>
              <q-btn
                flat
                round
                dense
                icon="mdi-plus"
                aria-label="Aumentar quantidade"
                @click="add(item)"
              />
            </div>
          </div>
        </article>

        <q-btn
          flat
          no-caps
          color="primary"
          icon="mdi-plus"
          label="Adicionar mais itens"
          :to="restaurantRoute('menu')"
          class="add-more-button"
        />

        <div class="cart-note">
          <q-icon name="mdi-information-outline" size="20px" />
          <span
            >A taxa e o prazo de entrega são confirmados pelo restaurante.</span
          >
        </div>
      </section>

      <aside class="checkout-card">
        <div class="checkout-card-heading">
          <div class="checkout-icon"
            ><q-icon name="mdi-receipt-text-outline"
          /></div>
          <div>
            <span>QUASE LÁ</span>
            <h2>Finalizar pedido</h2>
          </div>
        </div>

        <div class="order-totals">
          <div
            ><span>Subtotal</span><strong>{{ formatPrice(total) }}</strong></div
          >
          <div>
            <span>Entrega</span>
            <strong class="delivery-estimate">A combinar</strong>
          </div>
          <q-separator />
          <div class="summary-total">
            <span>Total do pedido</span>
            <strong>{{ formatPrice(total) }}</strong>
          </div>
          <small>O restaurante confirma o valor da entrega com você.</small>
        </div>

        <q-form class="checkout-form" @submit.prevent="checkout">
          <div class="form-section-heading">
            <strong>Seus dados</strong>
            <span>Preencha para receber seu pedido</span>
          </div>

          <div class="checkout-fields">
            <q-input
              v-model="form.customer_name"
              outlined
              rounded
              dense
              label="Nome completo"
              autocomplete="name"
              :rules="[value => Boolean(value?.trim()) || 'Informe seu nome']"
              lazy-rules
              class="field-full"
            >
              <template #prepend
                ><q-icon name="mdi-account-outline"
              /></template>
            </q-input>
            <q-input
              v-model="form.customer_phone"
              outlined
              rounded
              dense
              label="WhatsApp"
              mask="(##) #####-####"
              autocomplete="tel"
              :rules="[
                value =>
                  Boolean(value?.replace(/\D/g, '').length >= 10) ||
                  'Informe um telefone válido'
              ]"
              lazy-rules
              class="field-full"
            >
              <template #prepend><q-icon name="mdi-whatsapp" /></template>
            </q-input>
            <q-select
              v-model="form.delivery_type"
              outlined
              rounded
              dense
              emit-value
              map-options
              label="Como deseja receber?"
              :options="deliveryOptions"
              bottom-slots
              class="field-full"
            >
              <template #prepend><q-icon name="mdi-moped-outline" /></template>
            </q-select>
            <q-select
              v-model="form.payment_method"
              outlined
              rounded
              dense
              emit-value
              map-options
              label="Forma de pagamento"
              :options="paymentOptions"
              :rules="[
                value => Boolean(value) || 'Selecione a forma de pagamento'
              ]"
              lazy-rules
              class="field-full"
            >
              <template #prepend
                ><q-icon name="mdi-credit-card-outline"
              /></template>
            </q-select>
            <q-input
              v-if="form.delivery_type === 'delivery'"
              v-model="form.delivery_address"
              outlined
              rounded
              dense
              label="Endereço de entrega"
              autocomplete="street-address"
              :rules="[value => Boolean(value?.trim()) || 'Informe o endereço']"
              lazy-rules
              class="field-full"
            >
              <template #prepend
                ><q-icon name="mdi-map-marker-outline"
              /></template>
            </q-input>
            <q-input
              v-model="form.notes"
              outlined
              rounded
              dense
              type="textarea"
              label="Observações (opcional)"
              autogrow
              class="field-full"
            >
              <template #prepend
                ><q-icon name="mdi-note-text-outline"
              /></template>
            </q-input>
          </div>

          <q-btn
            unelevated
            rounded
            color="primary"
            size="lg"
            type="submit"
            label="Confirmar pedido"
            icon-right="mdi-arrow-right"
            :loading="submitting"
            class="checkout-button"
            dense
          />
          <div class="checkout-assurance">
            <q-icon name="mdi-lock-outline" />
            <span>Seus dados são usados somente para este pedido.</span>
          </div>
        </q-form>
      </aside>
    </main>
    <q-dialog v-model="orderDialog" persistent>
      <q-card class="order-confirmation">
        <q-card-section class="order-confirmation-header">
          <div class="order-confirmation-icon">
            <q-icon name="mdi-check" size="36px" />
          </div>
          <span class="order-confirmation-eyebrow">Pedido confirmado</span>
          <h2>Pedido recebido!</h2>
          <p>Seu pedido foi enviado ao restaurante com sucesso.</p>
        </q-card-section>

        <q-card-section class="order-confirmation-reference">
          <span>Número do pedido</span>
          <strong>{{ orderId }}</strong>
          <small>Guarde este número para acompanhar o andamento.</small>
        </q-card-section>

        <q-card-actions vertical class="order-confirmation-actions">
          <q-btn
            unelevated
            rounded
            color="primary"
            icon="mdi-map-marker-path"
            label="Acompanhar meu pedido"
            @click="trackOrder"
          />
          <q-btn
            outline
            rounded
            color="positive"
            icon="mdi-whatsapp"
            label="Enviar detalhes pelo WhatsApp"
            :href="whatsappUrl"
            target="_blank"
            rel="noopener noreferrer"
            @click="returnToMenu"
          />
          <q-btn
            flat
            rounded
            label="Voltar ao cardápio"
            @click="returnToMenu"
          />
        </q-card-actions>
      </q-card>
    </q-dialog>
  </q-page>
</template>

<script setup>
import { onMounted, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useMeta, useQuasar } from 'quasar'
import useCart from '@/composables/useCart'
import useRestaurant from '@/composables/useRestaurant'
import useRestaurantRoutes from '@/composables/useRestaurantRoutes'

const $q = useQuasar()
const route = useRoute()
const router = useRouter()
const { restaurantRoute, restaurantSlug } = useRestaurantRoutes()
const { restaurant, loadRestaurant } = useRestaurant()
const { cart, add, decrease, total, loadCart, submitOrder } =
  useCart(restaurantSlug)
useMeta(() => ({ title: restaurant.value?.name || 'Meu Restaurante' }))
const submitting = ref(false)
const orderDialog = ref(false)
const orderId = ref('')
const whatsappUrl = ref('')
const form = reactive({
  customer_name: '',
  customer_phone: '',
  delivery_type: 'delivery',
  delivery_address: '',
  payment_method: '',
  notes: ''
})
const deliveryOptions = [
  { label: 'Delivery', value: 'delivery' },
  { label: 'Retirada no local', value: 'pickup' }
]
const paymentOptions = [
  { label: 'Pix', value: 'pix' },
  { label: 'Dinheiro', value: 'cash' },
  { label: 'Cartão na entrega/retirada', value: 'card' }
]

function formatPrice(value) {
  return new Intl.NumberFormat('pt-BR', {
    style: 'currency',
    currency: 'BRL'
  }).format(value)
}

async function checkout() {
  submitting.value = true
  try {
    const items = cart.value
      .map(
        item =>
          `${item.quantity}x ${item.name} - ${formatPrice(item.price * item.quantity)}`
      )
      .join('\n')
    const orderTotal = formatPrice(total.value)
    const submittedOrderId = await submitOrder(form)
    orderId.value = submittedOrderId
    const message = [
      `Olá! Acabei de fazer um pedido pelo cardápio ${restaurant.value?.name || 'Meu Restaurante'}.`,
      `Pedido: ${submittedOrderId}`,
      `Cliente: ${form.customer_name}`,
      `WhatsApp: ${form.customer_phone}`,
      `Recebimento: ${form.delivery_type === 'delivery' ? 'Delivery' : 'Retirada'}`,
      form.delivery_type === 'delivery'
        ? `Endereço: ${form.delivery_address}`
        : '',
      `Pagamento: ${form.payment_method}`,
      'Itens:',
      items,
      `Total: ${orderTotal}`,
      form.notes ? `Observações: ${form.notes}` : ''
    ]
      .filter(Boolean)
      .join('\n')
    const phone = (restaurant.value?.phone || '5531992711146').replace(
      /\D/g,
      ''
    )
    const whatsappPhone = phone.length <= 11 ? `55${phone}` : phone
    whatsappUrl.value = `https://wa.me/${whatsappPhone}?text=${encodeURIComponent(message)}`
    orderDialog.value = true
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível finalizar seu pedido.'
    })
  } finally {
    submitting.value = false
  }
}

function returnToMenu() {
  orderDialog.value = false
  router.replace(restaurantRoute('menu'))
}

function trackOrder() {
  orderDialog.value = false
  router.push(
    restaurantRoute('order-tracking', {}, { order_id: orderId.value })
  )
}

onMounted(async () => {
  try {
    await loadCart(route.params.cartId)
    await loadRestaurant(restaurantSlug.value || 'sabores-da-li')
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível recuperar a sacola.'
    })
  }
})
</script>
