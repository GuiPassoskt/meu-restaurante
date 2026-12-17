<template>
  <q-page class="admin-content-page">
    <div class="admin-page-heading">
      <div>
        <span class="admin-page-eyebrow">ORGANIZE SEU CARDÁPIO</span>
        <h1>Categorias</h1>
        <p>Agrupe seus produtos para deixar a vitrine mais fácil de navegar.</p>
      </div>
      <q-btn
        unelevated
        square
        no-caps
        color="primary"
        icon="mdi-plus"
        label="Nova categoria"
        @click="openForm()"
      />
    </div>

    <q-card flat class="admin-data-card">
      <div class="admin-data-toolbar">
        <div class="admin-data-title">
          <span class="admin-data-icon admin-data-icon--violet">
            <q-icon name="mdi-shape-outline" />
          </span>
          <div>
            <strong>Categorias cadastradas</strong>
            <small>{{ categories.length }} grupos de produtos</small>
          </div>
        </div>
      </div>
      <q-table
        :rows="categories"
        :columns="columns"
        row-key="id"
        :loading="loading"
        flat
        hide-pagination
        :pagination="{ rowsPerPage: 0 }"
        class="admin-products-table"
      >
        <template #body-cell-active="props">
          <q-td :props="props">
            <q-toggle
              :model-value="props.row.active"
              color="positive"
              :label="props.row.active ? 'Visível' : 'Oculta'"
              :disable="savingId === props.row.id"
              @update:model-value="value => toggleActive(props.row, value)"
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
                @click="openForm(props.row)"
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
                loadError ? 'mdi-alert-circle-outline' : 'mdi-shape-outline'
              "
              size="38px"
            />
            <strong>{{
              loadError
                ? 'Não foi possível carregar as categorias'
                : 'Nenhuma categoria cadastrada'
            }}</strong>
            <span>{{
              loadError || 'Crie categorias como pratos, bebidas ou sobremesas.'
            }}</span>
            <q-btn
              v-if="loadError"
              flat
              no-caps
              color="primary"
              label="Tentar novamente"
              @click="loadCategories"
            />
          </div>
        </template>
      </q-table>
    </q-card>

    <q-dialog v-model="dialogOpen">
      <q-card class="admin-category-dialog">
        <q-card-section>
          <div class="admin-dialog-heading">
            <span class="admin-data-icon admin-data-icon--violet">
              <q-icon name="mdi-shape-outline" />
            </span>
            <div>
              <strong>{{
                editing ? 'Editar categoria' : 'Nova categoria'
              }}</strong>
              <small>Use um nome simples que ajude o cliente a escolher.</small>
            </div>
          </div>
        </q-card-section>
        <q-form @submit.prevent="save">
          <q-card-section class="admin-category-form">
            <q-input
              v-model="form.name"
              outlined
              dense
              square
              autofocus
              maxlength="60"
              label="Nome da categoria"
              :rules="[
                value => Boolean(value?.trim()) || 'Informe o nome da categoria'
              ]"
            />
            <q-input
              v-model.number="form.sort_order"
              outlined
              dense
              square
              type="number"
              min="0"
              label="Ordem de exibição"
            />
            <q-toggle
              v-model="form.active"
              color="positive"
              label="Exibir no cardápio público"
            />
          </q-card-section>
          <q-card-actions align="right" class="q-pa-md">
            <q-btn flat square no-caps label="Cancelar" v-close-popup />
            <q-btn
              unelevated
              square
              no-caps
              color="primary"
              type="submit"
              :loading="saving"
              :label="editing ? 'Salvar alterações' : 'Criar categoria'"
            />
          </q-card-actions>
        </q-form>
      </q-card>
    </q-dialog>
  </q-page>
</template>

<script setup>
import { onMounted, reactive, ref } from 'vue'
import { useQuasar } from 'quasar'
import useAdminRestaurant from '@/composables/useAdminRestaurant'

const $q = useQuasar()
const { listCategories, saveCategory, deleteCategory } = useAdminRestaurant()
const categories = ref([])
const loading = ref(true)
const loadError = ref('')
const saving = ref(false)
const savingId = ref(null)
const dialogOpen = ref(false)
const editing = ref(false)
const form = reactive({ id: null, name: '', sort_order: 0, active: true })
const columns = [
  {
    name: 'name',
    label: 'Categoria',
    field: 'name',
    align: 'left',
    sortable: true
  },
  {
    name: 'sort_order',
    label: 'Ordem',
    field: 'sort_order',
    align: 'left',
    sortable: true
  },
  { name: 'active', label: 'Visibilidade', field: 'active', align: 'left' },
  { name: 'actions', label: '', field: 'id', align: 'right' }
]

async function loadCategories() {
  loading.value = true
  loadError.value = ''
  try {
    categories.value = await listCategories()
  } catch (error) {
    loadError.value =
      error.message || 'Não foi possível carregar as categorias.'
    $q.notify({
      type: 'negative',
      message: loadError.value
    })
  } finally {
    loading.value = false
  }
}

function openForm(category) {
  editing.value = Boolean(category)
  Object.assign(
    form,
    category || { id: null, name: '', sort_order: 0, active: true }
  )
  dialogOpen.value = true
}

async function save() {
  saving.value = true
  try {
    const savedCategory = await saveCategory(form)
    if (editing.value) {
      categories.value = categories.value.map(category =>
        category.id === savedCategory.id ? savedCategory : category
      )
    } else {
      categories.value.push(savedCategory)
      categories.value.sort(
        (left, right) =>
          left.sort_order - right.sort_order ||
          left.name.localeCompare(right.name)
      )
    }
    dialogOpen.value = false
    $q.notify({
      type: 'positive',
      message: editing.value ? 'Categoria atualizada.' : 'Categoria criada.'
    })
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível salvar a categoria.'
    })
  } finally {
    saving.value = false
  }
}

async function toggleActive(category, active) {
  savingId.value = category.id
  try {
    const updated = await saveCategory({ ...category, active })
    categories.value = categories.value.map(item =>
      item.id === category.id ? updated : item
    )
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível atualizar a categoria.'
    })
  } finally {
    savingId.value = null
  }
}

function confirmDelete(category) {
  $q.dialog({
    title: 'Excluir categoria',
    message: `Deseja excluir "${category.name}"? Os produtos vinculados ficarão sem categoria.`,
    cancel: { flat: true, label: 'Cancelar' },
    ok: { color: 'negative', label: 'Excluir', unelevated: true },
    persistent: true
  }).onOk(async () => {
    try {
      await deleteCategory(category.id)
      categories.value = categories.value.filter(
        item => item.id !== category.id
      )
      $q.notify({ type: 'positive', message: 'Categoria excluída.' })
    } catch (error) {
      $q.notify({
        type: 'negative',
        message: error.message || 'Não foi possível excluir a categoria.'
      })
    }
  })
}

onMounted(loadCategories)
</script>
