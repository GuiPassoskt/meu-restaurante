import { createClient } from '@supabase/supabase-js'

const url = import.meta.env.QCLI_SUPABASE_URL || import.meta.env.SUPABASE_URL
const key =
  import.meta.env.QCLI_SUPABASE_ANON_KEY || import.meta.env.SUPABASE_KEY

export const isSupabaseConfigured = Boolean(url && key)

export const supabase = isSupabaseConfigured ? createClient(url, key) : null
