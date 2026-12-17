<template>
  <q-page class="admin-content-page">
    <div class="admin-page-heading">
      <div>
        <span class="admin-page-eyebrow">IDENTIDADE DA SUA VITRINE</span>
        <h1>Restaurante</h1>
        <p>Atualize as informações que aparecem para seus clientes.</p>
      </div>
    </div>

    <q-form class="admin-settings-form" @submit.prevent="save">
      <section class="admin-form-card">
        <div class="admin-form-card-heading">
          <span class="admin-data-icon admin-data-icon--green">
            <q-icon name="mdi-storefront-outline" />
          </span>
          <div>
            <strong>Dados públicos</strong>
            <small>As informações desta página aparecem na sua vitrine.</small>
          </div>
        </div>

        <div class="admin-form-grid">
          <q-input
            v-model="form.name"
            outlined
            dense
            square
            hide-bottom-space
            label="Nome do restaurante"
            maxlength="100"
            :rules="[value => Boolean(value?.trim()) || 'Informe o nome']"
          />
          <q-input
            v-model="form.phone"
            outlined
            dense
            square
            hide-bottom-space
            type="tel"
            label="WhatsApp para pedidos"
            mask="(##) #####-####"
            autocomplete="tel"
            :rules="[
              value =>
                value?.replace(/\D/g, '').length >= 10 ||
                'Informe um WhatsApp válido'
            ]"
          >
            <template #prepend><q-icon name="mdi-whatsapp" /></template>
          </q-input>
          <q-input
            v-model="form.description"
            outlined
            dense
            square
            hide-bottom-space
            type="textarea"
            autogrow
            maxlength="300"
            label="Descrição curta"
            class="admin-form-full"
          />
          <q-input
            v-model="form.address"
            outlined
            dense
            square
            hide-bottom-space
            label="Endereço"
            maxlength="250"
            class="admin-form-full"
          >
            <template #prepend>
              <q-icon name="mdi-map-marker-outline" />
            </template>
          </q-input>
          <q-toggle
            v-model="form.is_open"
            color="positive"
            label="Restaurante aberto para receber pedidos"
          />
        </div>
      </section>

      <div class="admin-form-card admin-settings-link-card">
        <div class="admin-settings-link-copy">
          <span class="admin-data-icon admin-data-icon--orange">
            <q-icon name="mdi-link-variant" />
          </span>
          <div>
            <strong>Link público do cardápio</strong>
            <small>{{ publicUrl }}</small>
          </div>
        </div>
        <q-btn
          flat
          square
          no-caps
          color="primary"
          icon="mdi-content-copy"
          label="Copiar"
          @click="copyLink"
        />
      </div>

      <div class="admin-form-actions">
        <q-btn
          unelevated
          square
          no-caps
          color="primary"
          type="submit"
          :loading="saving"
          label="Salvar informações"
          icon-right="mdi-check"
        />
      </div>
    </q-form>
  </q-page>
</template>

<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { copyToClipboard, useQuasar } from 'quasar'
import useAdminRestaurant from '@/composables/useAdminRestaurant'

const $q = useQuasar()
const { restaurant, loadRestaurant, updateRestaurant } = useAdminRestaurant()
const saving = ref(false)
const form = reactive({
  name: '',
  phone: '',
  description: '',
  address: '',
  is_open: true
})
const publicUrl = computed(() =>
  restaurant.value?.slug
    ? `${window.location.origin}/r/${restaurant.value.slug}`
    : ''
)

async function loadForm() {
  try {
    const data = await loadRestaurant()
    Object.assign(form, {
      name: data.name || '',
      phone: data.phone || '',
      description: data.description || '',
      address: data.address || '',
      is_open: data.is_open
    })
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível carregar o restaurante.'
    })
  }
}

async function save() {
  saving.value = true
  try {
    await updateRestaurant(form)
    $q.notify({
      type: 'positive',
      message: 'Informações do restaurante atualizadas.'
    })
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível salvar as informações.'
    })
  } finally {
    saving.value = false
  }
}

async function copyLink() {
  try {
    await copyToClipboard(publicUrl.value)
    $q.notify({ type: 'positive', message: 'Link do cardápio copiado.' })
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível copiar o link.'
    })
  }
}

onMounted(loadForm)
</script>
