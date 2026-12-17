import { ref } from 'vue'
import { supabase } from '@/services/supabase'

const user = ref(null)

if (supabase) {
  supabase.auth.onAuthStateChange((_event, session) => {
    user.value = session?.user || null
  })
}

function requireSupabase() {
  if (!supabase) {
    throw new Error('Configure o Supabase antes de acessar o painel.')
  }
  return supabase
}

export default function useAuth() {
  async function getSession() {
    const client = requireSupabase()
    const { data, error } = await client.auth.getSession()
    if (error) throw error
    user.value = data.session?.user || null
    return data.session
  }

  async function login({ email, password }) {
    const client = requireSupabase()
    const { data, error } = await client.auth.signInWithPassword({
      email,
      password
    })
    if (error) throw error
    user.value = data.user
    return data.user
  }

  async function register({
    name,
    restaurantName,
    restaurantSlug,
    restaurantPhone,
    email,
    password
  }) {
    const client = requireSupabase()
    const { data, error } = await client.auth.signUp({
      email,
      password,
      options: {
        data: {
          full_name: name.trim(),
          restaurant_name: restaurantName.trim(),
          restaurant_slug: restaurantSlug,
          restaurant_phone: restaurantPhone
        },
        emailRedirectTo: `${window.location.origin}/admin/login`
      }
    })
    if (error) throw error
    user.value = data.session?.user || null
    return data
  }

  async function logout() {
    const client = requireSupabase()
    const { error } = await client.auth.signOut()
    if (error) throw error
    user.value = null
  }

  async function sendPasswordReset(email) {
    const client = requireSupabase()
    const { error } = await client.auth.resetPasswordForEmail(email, {
      redirectTo: `${window.location.origin}/admin/reset-password`
    })
    if (error) throw error
  }

  async function updatePassword(password) {
    const client = requireSupabase()
    const { data, error } = await client.auth.updateUser({ password })
    if (error) throw error
    user.value = data.user
    return data.user
  }

  return {
    user,
    getSession,
    login,
    register,
    logout,
    sendPasswordReset,
    updatePassword
  }
}
