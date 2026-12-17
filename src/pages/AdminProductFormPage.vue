<template>
  <q-page class="admin-content-page">
    <div class="admin-page-heading">
      <div>
        <span class="admin-page-eyebrow">GERENCIAR CARDÁPIO</span>
        <h1>{{ isEditing ? 'Editar produto' : 'Novo produto' }}</h1>
        <p>Adicione as informações que seus clientes verão na vitrine.</p>
      </div>
      <q-btn
        flat
        square
        no-caps
        icon="mdi-arrow-left"
        label="Voltar aos produtos"
        :to="{ name: 'admin-products' }"
      />
    </div>

    <q-form class="admin-product-form" @submit.prevent="save">
      <section class="admin-form-card">
        <div class="admin-form-card-heading">
          <span class="admin-data-icon admin-data-icon--orange">
            <q-icon name="mdi-food-variant" />
          </span>
          <div>
            <strong>Informações do produto</strong>
            <small>Nome, descrição, categoria e preço.</small>
          </div>
        </div>

        <div class="admin-form-grid">
          <q-input
            v-model="form.name"
            outlined
            dense
            square
            hide-bottom-space
            label="Nome do produto"
            maxlength="100"
            :rules="[value => Boolean(value?.trim()) || 'Informe o nome']"
          />
          <q-select
            v-model="form.category_id"
            outlined
            dense
            square
            clearable
            emit-value
            map-options
            option-value="id"
            option-label="name"
            label="Categoria"
            :options="categories"
          />
          <q-input
            v-model="form.price"
            outlined
            dense
            square
            hide-bottom-space
            type="number"
            min="0"
            step="0.01"
            prefix="R$"
            label="Preço"
            :rules="[
              value =>
                (value !== '' && Number(value) >= 0) ||
                'Informe um preço válido'
            ]"
          />
          <q-input
            v-model.number="form.sort_order"
            outlined
            dense
            square
            type="number"
            min="0"
            label="Ordem no cardápio"
          />
          <q-input
            v-model="form.description"
            outlined
            dense
            square
            type="textarea"
            rows="4"
            maxlength="1000"
            label="Descrição"
            class="admin-form-full"
          />
        </div>
      </section>

      <section class="admin-form-card">
        <div class="admin-form-card-heading">
          <span class="admin-data-icon admin-data-icon--green">
            <q-icon name="mdi-image-outline" />
          </span>
          <div>
            <strong>Imagem e disponibilidade</strong>
            <small>Uma boa foto ajuda o cliente a escolher.</small>
          </div>
        </div>

        <div class="admin-product-media-fields">
          <div class="admin-image-preview">
            <q-img
              v-if="imagePreview"
              :src="imagePreview"
              fit="cover"
              alt="Prévia da imagem do produto"
            />
            <q-icon v-else name="mdi-image-outline" size="32px" />
          </div>
          <q-file
            v-model="imageFile"
            outlined
            dense
            square
            hide-bottom-space
            accept="image/*"
            max-file-size="5242880"
            label="Escolher imagem (máximo 5 MB)"
            @rejected="handleRejectedFile"
          >
            <template #prepend><q-icon name="mdi-camera-outline" /></template>
          </q-file>
          <q-input
            v-model="form.image_url"
            outlined
            dense
            square
            label="Ou informe a URL da imagem"
            hint="Uma imagem enviada pelo formulário substitui a URL."
          >
            <template #prepend><q-icon name="mdi-link-variant" /></template>
          </q-input>
          <q-toggle
            v-model="form.available"
            color="positive"
            label="Produto disponível para pedidos"
          />
        </div>
      </section>

      <div class="admin-form-actions">
        <q-btn
          unelevated
          square
          no-caps
          color="primary"
          type="submit"
          :loading="saving"
          :label="isEditing ? 'Salvar alterações' : 'Cadastrar produto'"
          icon-right="mdi-check"
        />
        <q-btn
          flat
          square
          no-caps
          label="Cancelar"
          :to="{ name: 'admin-products' }"
        />
      </div>
    </q-form>
  </q-page>
</template>

<script setup>
import { computed, onMounted, onUnmounted, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useQuasar } from 'quasar'
import useAdminRestaurant from '@/composables/useAdminRestaurant'

const route = useRoute()
const router = useRouter()
const $q = useQuasar()
const { listCategories, listProducts, saveProduct, uploadProductImage } =
  useAdminRestaurant()
const categories = ref([])
const imageFile = ref(null)
const imageObjectUrl = ref('')
const saving = ref(false)
const form = reactive({
  id: null,
  name: '',
  description: '',
  category_id: null,
  price: '',
  image_url: '',
  available: true,
  sort_order: 0
})
const isEditing = computed(() => Boolean(route.params.id))
const imagePreview = computed(
  () => imageObjectUrl.value || form.image_url || ''
)

function handleRejectedFile() {
  $q.notify({
    type: 'negative',
    message: 'Escolha uma imagem de até 5 MB.'
  })
}

async function loadForm() {
  try {
    categories.value = await listCategories()
    if (isEditing.value) {
      const products = await listProducts()
      const product = products.find(item => item.id === route.params.id)
      if (!product) throw new Error('O produto não foi encontrado.')
      Object.assign(form, {
        ...product,
        price: Number(product.price),
        category_id: product.category_id || null,
        sort_order: Number(product.sort_order) || 0
      })
    }
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível carregar o formulário.'
    })
    if (isEditing.value) router.replace({ name: 'admin-products' })
  }
}

async function save() {
  saving.value = true
  try {
    if (imageFile.value) {
      form.image_url = await uploadProductImage(imageFile.value)
    }
    await saveProduct(form)
    $q.notify({
      type: 'positive',
      message: isEditing.value ? 'Produto atualizado.' : 'Produto cadastrado.'
    })
    await router.replace({ name: 'admin-products' })
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível salvar o produto.'
    })
  } finally {
    saving.value = false
  }
}

onMounted(loadForm)
watch(imageFile, file => {
  if (imageObjectUrl.value) URL.revokeObjectURL(imageObjectUrl.value)
  imageObjectUrl.value = file ? URL.createObjectURL(file) : ''
})

onUnmounted(() => {
  if (imageObjectUrl.value) URL.revokeObjectURL(imageObjectUrl.value)
})
</script>
