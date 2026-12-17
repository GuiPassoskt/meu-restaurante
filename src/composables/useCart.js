import { computed, ref, unref } from 'vue'
import { supabase } from '@/services/supabase'

const DEFAULT_RESTAURANT_SLUG = 'sabores-da-li'
const cartStates = new Map()

function getCartState(restaurantSlug) {
  const key = restaurantSlug || DEFAULT_RESTAURANT_SLUG
  if (cartStates.has(key)) return cartStates.get(key)

  const suffix = key === DEFAULT_RESTAURANT_SLUG ? '' : `:${key}`
  const idStorageKey = `restaurant-cart-id${suffix}`
  const cartStorageKey = `restaurant-cart${suffix}`
  const cartId = ref(localStorage.getItem(idStorageKey) || crypto.randomUUID())
  const cart = ref([])
  const storedCart = localStorage.getItem(cartStorageKey)

  if (storedCart) {
    try {
      cart.value = JSON.parse(storedCart)
    } catch (error) {
      console.error('Não foi possível recuperar a sacola salva.', error)
      cart.value = []
    }
  }
  localStorage.setItem(idStorageKey, cartId.value)

  const state = { key, cart, cartId, cartStorageKey, idStorageKey }
  cartStates.set(key, state)
  return state
}

function persist(state) {
  localStorage.setItem(state.cartStorageKey, JSON.stringify(state.cart.value))
}

export default function useCart(restaurantSlug = DEFAULT_RESTAURANT_SLUG) {
  const currentState = () =>
    getCartState(unref(restaurantSlug) || DEFAULT_RESTAURANT_SLUG)
  const cart = computed({
    get: () => currentState().cart.value,
    set: value => {
      currentState().cart.value = value
    }
  })
  const cartId = computed({
    get: () => currentState().cartId.value,
    set: value => {
      const state = currentState()
      state.cartId.value = value
      localStorage.setItem(state.idStorageKey, value)
    }
  })

  async function syncCartItem(product, quantity, state = currentState()) {
    if (!supabase) return
    const { error } = await supabase.rpc('sync_cart_item', {
      p_cart_id: state.cartId.value,
      p_product_id: product.id,
      p_quantity: quantity
    })
    if (error) throw error
  }

  async function loadCart(id = cartId.value) {
    const state = currentState()
    state.cartId.value = id
    localStorage.setItem(state.idStorageKey, id)
    if (!supabase) return

    const { data, error } = await supabase.rpc('get_cart_items', {
      p_cart_id: id
    })
    if (error) throw error
    state.cart.value = (data || []).map(item => ({
      id: item.product_id,
      category_id: item.category_id,
      name: item.product_name,
      description: item.description,
      price: Number(item.price),
      image_url: item.image_url,
      quantity: item.quantity
    }))
    persist(state)
  }

  const add = async (product, quantity = 1) => {
    if (!Number.isInteger(quantity) || quantity < 1) {
      throw new RangeError('A quantidade deve ser um número inteiro positivo.')
    }

    const state = currentState()
    const current = state.cart.value.find(item => item.id === product.id)
    const newQuantity = (current?.quantity || 0) + quantity
    await syncCartItem(product, newQuantity, state)
    if (current) {
      current.quantity = newQuantity
    } else {
      state.cart.value.push({ ...product, quantity: newQuantity })
    }
    persist(state)
  }

  const decrease = async productId => {
    const state = currentState()
    const current = state.cart.value.find(item => item.id === productId)
    if (!current) return
    const quantity = current.quantity - 1
    await syncCartItem(current, Math.max(quantity, 0), state)
    if (quantity <= 0) {
      state.cart.value = state.cart.value.filter(item => item.id !== productId)
    } else {
      current.quantity = quantity
    }
    persist(state)
  }

  const remove = async productId => {
    const state = currentState()
    const current = state.cart.value.find(item => item.id === productId)
    if (!current) return
    await syncCartItem(current, 0, state)
    state.cart.value = state.cart.value.filter(item => item.id !== productId)
    persist(state)
  }

  const clear = () => {
    const state = currentState()
    state.cart.value = []
    persist(state)
  }

  const total = computed(() =>
    cart.value.reduce(
      (sum, item) => sum + Number(item.price) * item.quantity,
      0
    )
  )

  const submitOrder = async form => {
    const state = currentState()
    if (!supabase)
      throw new Error('Configure o Supabase antes de enviar o pedido.')
    const { data, error } = await supabase.rpc('place_cart_order', {
      p_cart_id: state.cartId.value,
      p_customer_name: form.customer_name,
      p_customer_phone: form.customer_phone,
      p_delivery_type: form.delivery_type,
      p_delivery_address: form.delivery_address || null,
      p_payment_method: form.payment_method,
      p_notes: form.notes || null
    })
    if (error) throw error
    state.cart.value = []
    state.cartId.value = crypto.randomUUID()
    localStorage.setItem(state.idStorageKey, state.cartId.value)
    persist(state)
    return data
  }

  return {
    cart,
    cartId,
    add,
    decrease,
    remove,
    clear,
    loadCart,
    submitOrder,
    total
  }
}
