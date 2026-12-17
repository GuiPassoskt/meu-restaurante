import { computed } from 'vue'
import { useRoute } from 'vue-router'

const routeNames = {
  home: 'home',
  menu: 'menu',
  cart: 'cart',
  'order-tracking': 'order-tracking'
}

export default function useRestaurantRoutes() {
  const route = useRoute()
  const restaurantSlug = computed(() => {
    const slug = route.params.restaurantSlug
    return typeof slug === 'string' ? slug : null
  })

  function restaurantRoute(name, params = {}, query) {
    const routeName = routeNames[name]
    if (!routeName) {
      throw new Error(`Rota pública desconhecida: ${name}`)
    }

    if (!restaurantSlug.value) {
      return { name: routeName, params, query }
    }

    return {
      name: `restaurant-${routeName}`,
      params: { restaurantSlug: restaurantSlug.value, ...params },
      query
    }
  }

  return { restaurantRoute, restaurantSlug }
}
