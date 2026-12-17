import { ref } from 'vue'
import { supabase, isSupabaseConfigured } from '@/services/supabase'

const DEFAULT_RESTAURANT_SLUG = 'sabores-da-li'
const restaurant = ref(null)
const categories = ref([
  { id: 'pratos', name: 'Pratos do dia', sort_order: 1 },
  { id: 'massas', name: 'Massas', sort_order: 2 },
  { id: 'bebidas', name: 'Bebidas', sort_order: 3 }
])

const products = ref([
  {
    id: 'frango-quiabo',
    category_id: 'pratos',
    name: 'Frango com Quiabo',
    description: 'Sobrecoxa, arroz, feijão, angu e salada.',
    price: 21,
    image_url: '',
    available: true
  },
  {
    id: 'carne-moida',
    category_id: 'pratos',
    name: 'Carne Moída',
    description: 'Arroz, feijão, angu, moranga e salada.',
    price: 21,
    image_url: '',
    available: true
  },
  {
    id: 'lombo-maracuja',
    category_id: 'pratos',
    name: 'Lombo ao Molho de Maracujá',
    description: 'Lombo, arroz, feijão, angu, moranga e salada.',
    price: 21,
    image_url: '',
    available: true
  },
  {
    id: 'omelete',
    category_id: 'pratos',
    name: 'Omelete',
    description: 'Ovos, queijo e presunto com acompanhamentos.',
    price: 23,
    image_url: '',
    available: true
  },
  {
    id: 'espaguete',
    category_id: 'massas',
    name: 'Espaguete na chapa',
    description: 'Espaguete com bacon e molho especial.',
    price: 23,
    image_url: '',
    available: false
  },
  {
    id: 'suco-laranja',
    category_id: 'bebidas',
    name: 'Suco de Laranja',
    description: 'Suco natural, servido gelado.',
    price: 8,
    image_url: '',
    available: true
  }
])

export default function useRestaurant() {
  const loading = ref(false)

  async function loadRestaurant(slug = DEFAULT_RESTAURANT_SLUG) {
    if (!isSupabaseConfigured || !supabase) {
      if (slug !== DEFAULT_RESTAURANT_SLUG) {
        restaurant.value = null
        categories.value = []
        products.value = []
        throw new Error('Configure o Supabase para carregar este restaurante.')
      }
      restaurant.value = {
        id: null,
        slug,
        name: 'Sabores da LI',
        description: 'Comida feita com carinho.',
        phone: '5531992711146',
        address: 'R. Maria Beatriz, 191 · Havaí · Belo Horizonte',
        delivery_min_minutes: 20,
        delivery_max_minutes: 60,
        is_open: true
      }
      return restaurant.value
    }

    loading.value = true
    restaurant.value = null
    categories.value = []
    products.value = []
    try {
      const { data: restaurantData, error: restaurantError } = await supabase
        .from('restaurants')
        .select(
          'id, name, slug, description, phone, address, delivery_min_minutes, delivery_max_minutes, is_open, primary_color'
        )
        .eq('slug', slug)
        .maybeSingle()
      if (restaurantError) throw restaurantError
      if (!restaurantData)
        throw new Error('Este restaurante não foi encontrado.')

      const [categoryResult, productResult] = await Promise.all([
        supabase
          .from('restaurant_categories')
          .select('*')
          .eq('restaurant_id', restaurantData.id)
          .eq('active', true)
          .order('sort_order'),
        supabase
          .from('products')
          .select('*')
          .eq('restaurant_id', restaurantData.id)
          .order('sort_order')
      ])
      if (categoryResult.error) throw categoryResult.error
      if (productResult.error) throw productResult.error
      restaurant.value = restaurantData
      categories.value = categoryResult.data || []
      products.value = productResult.data || []
      return restaurantData
    } finally {
      loading.value = false
    }
  }

  return { restaurant, categories, products, loading, loadRestaurant }
}
