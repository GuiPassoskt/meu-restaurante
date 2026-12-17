<template>
  <q-page class="admin-content-page">
    <div class="admin-page-heading">
      <div>
        <span class="admin-page-eyebrow">SEU CARDÁPIO</span>
        <h1>Produtos</h1>
        <p>Cadastre pratos e bebidas e controle o que está disponível.</p>
      </div>
      <q-btn
        unelevated
        square
        no-caps
        color="primary"
        icon="mdi-plus"
        label="Novo produto"
        :to="{ name: 'admin-product-create' }"
      />
    </div>

    <q-card flat class="admin-data-card">
      <div class="admin-data-toolbar">
        <div class="admin-data-title">
          <span class="admin-data-icon admin-data-icon--orange">
            <q-icon name="mdi-food-variant" />
          </span>
          <div>
            <strong>Produtos cadastrados</strong>
            <small>{{ products.length }} itens no seu cardápio</small>
          </div>
        </div>
        <q-input
          v-model="filter"
          outlined
          dense
          square
          clearable
          placeholder="Buscar produto"
          class="admin-search"
          aria-label="Buscar produto"
        >
          <template #prepend><q-icon name="mdi-magnify" /></template>
        </q-input>
      </div>

      <q-table
        :rows="products"
        :columns="columns"
        :filter="filter"
        row-key="id"
        :loading="loading"
        flat
        hide-pagination
        :pagination="{ rowsPerPage: 0 }"
        class="admin-products-table"
      >
        <template #body-cell-image_url="props">
          <q-td :props="props">
            <q-avatar rounded size="48px" class="admin-product-avatar">
              <img
                v-if="props.row.image_url"
                :src="props.row.image_url"
                :alt="`Imagem de ${props.row.name}`"
              />
              <q-icon v-else name="mdi-image-outline" />
            </q-avatar>
          </q-td>
        </template>
        <template #body-cell-price="props">
          <q-td :props="props">
            <strong class="admin-product-price">{{
              formatPrice(props.row.price)
            }}</strong>
          </q-td>
        </template>
        <template #body-cell-available="props">
          <q-td :props="props">
            <q-toggle
              :model-value="props.row.available"
              color="positive"
              :label="props.row.available ? 'Disponível' : 'Indisponível'"
              :disable="savingId === props.row.id"
              @update:model-value="
                value => toggleAvailability(props.row, value)
              "
            />
          </q-td>
        </template>
        <template #body-cell-actions="props">
          <q-td :props="props">
            <div class="admin-table-actions">
              <q-btn
                flat
                round
                dense
                icon="mdi-pencil-outline"
                color="primary"
                :aria-label="`Editar ${props.row.name}`"
                :to="{
                  name: 'admin-product-edit',
                  params: { id: props.row.id }
                }"
              />
              <q-btn
                flat
                round
                dense
                icon="mdi-trash-can-outline"
                color="negative"
                :aria-label="`Excluir ${props.row.name}`"
                @click="confirmDelete(props.row)"
              />
            </div>
          </q-td>
        </template>
        <template #no-data>
          <div class="admin-empty-state">
            <q-icon
              :name="
                loadError ? 'mdi-alert-circle-outline' : 'mdi-food-off-outline'
              "
              size="38px"
            />
            <strong>{{
              loadError
                ? 'Não foi possível carregar os produtos'
                : 'Nenhum produto cadastrado'
            }}</strong>
            <span>{{
              loadError || 'Adicione o primeiro item para montar sua vitrine.'
            }}</span>
            <q-btn
              v-if="loadError"
              flat
              no-caps
              color="primary"
              label="Tentar novamente"
              @click="loadProducts"
            />
            <q-btn
              v-else
              flat
              no-caps
              color="primary"
              label="Cadastrar produto"
              :to="{ name: 'admin-product-create' }"
            />
          </div>
        </template>
      </q-table>
    </q-card>
  </q-page>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useQuasar } from 'quasar'
import useAdminRestaurant from '@/composables/useAdminRestaurant'

const $q = useQuasar()
const { listProducts, saveProduct, deleteProduct } = useAdminRestaurant()
const products = ref([])
const loading = ref(true)
const loadError = ref('')
const filter = ref('')
const savingId = ref(null)
const columns = [
  { name: 'image_url', label: '', field: 'image_url', align: 'left' },
  {
    name: 'name',
    label: 'Produto',
    field: 'name',
    align: 'left',
    sortable: true
  },
  {
    name: 'restaurant_categories',
    label: 'Categoria',
    field: row => row.restaurant_categories?.name || 'Sem categoria',
    align: 'left',
    sortable: true
  },
  {
    name: 'price',
    label: 'Preço',
    field: 'price',
    align: 'left',
    sortable: true
  },
  {
    name: 'available',
    label: 'Disponibilidade',
    field: 'available',
    align: 'left'
  },
  { name: 'actions', label: '', field: 'id', align: 'right' }
]

function formatPrice(value) {
  return new Intl.NumberFormat('pt-BR', {
    style: 'currency',
    currency: 'BRL'
  }).format(Number(value) || 0)
}

async function loadProducts() {
  loading.value = true
  loadError.value = ''
  try {
    products.value = await listProducts()
  } catch (error) {
    loadError.value = error.message || 'Não foi possível carregar os produtos.'
    $q.notify({
      type: 'negative',
      message: loadError.value
    })
  } finally {
    loading.value = false
  }
}

async function toggleAvailability(product, available) {
  savingId.value = product.id
  try {
    const updated = await saveProduct({ ...product, available })
    products.value = products.value.map(item =>
      item.id === product.id ? { ...item, ...updated } : item
    )
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível atualizar a disponibilidade.'
    })
  } finally {
    savingId.value = null
  }
}

function confirmDelete(product) {
  $q.dialog({
    title: 'Excluir produto',
    message: `Deseja excluir "${product.name}" do cardápio?`,
    cancel: { flat: true, label: 'Cancelar' },
    ok: { color: 'negative', label: 'Excluir', unelevated: true },
    persistent: true
  }).onOk(async () => {
    try {
      await deleteProduct(product.id)
      products.value = products.value.filter(item => item.id !== product.id)
      $q.notify({ type: 'positive', message: 'Produto excluído.' })
    } catch (error) {
      $q.notify({
        type: 'negative',
        message: error.message || 'Não foi possível excluir o produto.'
      })
    }
  })
}

onMounted(loadProducts)
</script>
