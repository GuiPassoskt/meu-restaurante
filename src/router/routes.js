const routes = [
  {
    path: '/',
    component: () => import('@/layouts/MainLayout.vue'),
    children: [
      {
        path: '',
        name: 'home',
        component: () => import('@/pages/HomePage.vue')
      },
      {
        path: 'products',
        name: 'menu',
        component: () => import('@/pages/MenuPage.vue')
      },
      {
        path: 'cart/:cartId',
        name: 'cart',
        component: () => import('@/pages/CartPage.vue')
      },
      {
        path: 'tracking',
        name: 'order-tracking',
        component: () => import('@/pages/TrackingPage.vue')
      }
    ]
  },
  {
    path: '/r/:restaurantSlug',
    component: () => import('@/layouts/MainLayout.vue'),
    children: [
      {
        path: '',
        name: 'restaurant-home',
        component: () => import('@/pages/HomePage.vue')
      },
      {
        path: 'products',
        name: 'restaurant-menu',
        component: () => import('@/pages/MenuPage.vue')
      },
      {
        path: 'cart/:cartId',
        name: 'restaurant-cart',
        component: () => import('@/pages/CartPage.vue')
      },
      {
        path: 'tracking',
        name: 'restaurant-order-tracking',
        component: () => import('@/pages/TrackingPage.vue')
      }
    ]
  },
  {
    path: '/admin/login',
    name: 'admin-login',
    component: () => import('@/pages/AdminAuthPage.vue'),
    meta: { authMode: 'login' }
  },
  {
    path: '/admin/register',
    name: 'admin-register',
    component: () => import('@/pages/AdminAuthPage.vue'),
    meta: { authMode: 'register' }
  },
  {
    path: '/admin/forgot-password',
    name: 'admin-forgot-password',
    component: () => import('@/pages/AdminAuthPage.vue'),
    meta: { authMode: 'forgot-password' }
  },
  {
    path: '/admin/reset-password',
    name: 'admin-reset-password',
    component: () => import('@/pages/AdminAuthPage.vue'),
    meta: { authMode: 'reset-password' }
  },
  {
    path: '/admin',
    component: () => import('@/layouts/AdminLayout.vue'),
    meta: { requiresAuth: true },
    children: [
      {
        path: '',
        redirect: { name: 'admin-products' }
      },
      {
        path: 'products',
        name: 'admin-products',
        component: () => import('@/pages/AdminProductsPage.vue')
      },
      {
        path: 'products/new',
        name: 'admin-product-create',
        component: () => import('@/pages/AdminProductFormPage.vue')
      },
      {
        path: 'products/:id',
        name: 'admin-product-edit',
        component: () => import('@/pages/AdminProductFormPage.vue')
      },
      {
        path: 'categories',
        name: 'admin-categories',
        component: () => import('@/pages/AdminCategoriesPage.vue')
      },
      {
        path: 'settings',
        name: 'admin-settings',
        component: () => import('@/pages/AdminSettingsPage.vue')
      }
    ]
  },

  // Always leave this as last one,
  // but you can also remove it
  {
    path: '/:catchAll(.*)*',
    component: () => import('@/pages/ErrorNotFound.vue')
  }
]

export default routes
