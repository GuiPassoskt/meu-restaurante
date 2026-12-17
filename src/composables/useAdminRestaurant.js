import { ref } from 'vue'
import { supabase } from '@/services/supabase'
import useAuth from '@/composables/useAuth'

const restaurant = ref(null)
const loading = ref(false)

function requireSupabase() {
  if (!supabase) {
    throw new Error('Configure o Supabase antes de acessar o painel.')
  }
  return supabase
}

export default function useAdminRestaurant() {
  const { user } = useAuth()

  async function loadRestaurant() {
    const client = requireSupabase()
    if (!user.value) {
      throw new Error('Sua sessão expirou. Entre novamente para continuar.')
    }

    loading.value = true
    try {
      const { data, error } = await client.rpc('get_my_restaurant')
      if (error) throw error
      if (!data?.length) {
        throw new Error(
          'Esta conta ainda não tem um restaurante associado. Crie uma conta pelo cadastro do painel.'
        )
      }
      restaurant.value = data[0]
      return data[0]
    } finally {
      loading.value = false
    }
  }

  async function updateRestaurant(values) {
    const client = requireSupabase()
    if (!restaurant.value) await loadRestaurant()
    const { data, error } = await client
      .from('restaurants')
      .update({
        name: values.name.trim(),
        description: values.description?.trim() || null,
        phone: values.phone.replace(/\D/g, ''),
        address: values.address?.trim() || null,
        is_open: Boolean(values.is_open)
      })
      .eq('id', restaurant.value.id)
      .select(
        'id, name, slug, description, phone, address, delivery_min_minutes, delivery_max_minutes, is_open'
      )
      .single()
    if (error) throw error
    restaurant.value = data
    return data
  }

  async function listCategories() {
    const client = requireSupabase()
    if (!restaurant.value) await loadRestaurant()
    const { data, error } = await client
      .from('restaurant_categories')
      .select('id, name, sort_order, active, created_at')
      .eq('restaurant_id', restaurant.value.id)
      .order('sort_order')
      .order('name')
    if (error) throw error
    return data || []
  }

  async function saveCategory(category) {
    const client = requireSupabase()
    if (!restaurant.value) await loadRestaurant()
    const values = {
      name: category.name.trim(),
      sort_order: Number(category.sort_order) || 0,
      active: Boolean(category.active),
      restaurant_id: restaurant.value.id
    }
    const query = category.id
      ? client
          .from('restaurant_categories')
          .update(values)
          .eq('id', category.id)
          .eq('restaurant_id', restaurant.value.id)
      : client.from('restaurant_categories').insert(values)
    const { data, error } = await query.select().single()
    if (error) throw error
    return data
  }

  async function deleteCategory(categoryId) {
    const client = requireSupabase()
    if (!restaurant.value) await loadRestaurant()
    const { error } = await client
      .from('restaurant_categories')
      .delete()
      .eq('id', categoryId)
      .eq('restaurant_id', restaurant.value.id)
    if (error) throw error
  }

  async function listProducts() {
    const client = requireSupabase()
    if (!restaurant.value) await loadRestaurant()
    const { data, error } = await client
      .from('products')
      .select(
        'id, category_id, name, description, price, image_url, available, sort_order, restaurant_categories(name)'
      )
      .eq('restaurant_id', restaurant.value.id)
      .order('sort_order')
      .order('name')
    if (error) throw error
    return data || []
  }

  async function saveProduct(product) {
    const client = requireSupabase()
    if (!restaurant.value) await loadRestaurant()
    const values = {
      restaurant_id: restaurant.value.id,
      category_id: product.category_id || null,
      name: product.name.trim(),
      description: product.description?.trim() || null,
      price: Number(product.price),
      image_url: product.image_url || null,
      available: Boolean(product.available),
      sort_order: Number(product.sort_order) || 0
    }
    const query = product.id
      ? client
          .from('products')
          .update(values)
          .eq('id', product.id)
          .eq('restaurant_id', restaurant.value.id)
      : client.from('products').insert(values)
    const { data, error } = await query.select().single()
    if (error) throw error
    return data
  }

  async function deleteProduct(productId) {
    const client = requireSupabase()
    if (!restaurant.value) await loadRestaurant()
    const { error } = await client
      .from('products')
      .delete()
      .eq('id', productId)
      .eq('restaurant_id', restaurant.value.id)
    if (error) throw error
  }

  async function uploadProductImage(file) {
    const client = requireSupabase()
    if (!restaurant.value) await loadRestaurant()
    const extension = file.name.split('.').pop()?.toLowerCase() || 'jpg'
    const path = `${restaurant.value.id}/${crypto.randomUUID()}.${extension}`
    const { error } = await client.storage
      .from('restaurant-products')
      .upload(path, file, { cacheControl: '3600', upsert: false })
    if (error) throw error
    const { data } = client.storage
      .from('restaurant-products')
      .getPublicUrl(path)
    return data.publicUrl
  }

  return {
    restaurant,
    loading,
    loadRestaurant,
    updateRestaurant,
    listCategories,
    saveCategory,
    deleteCategory,
    listProducts,
    saveProduct,
    deleteProduct,
    uploadProductImage
  }
}
