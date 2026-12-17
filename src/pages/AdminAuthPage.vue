<template>
  <q-layout view="lHh Lpr lFf" class="admin-auth-layout">
    <q-page-container>
      <q-page class="admin-auth-page">
        <div class="admin-auth-shell">
          <section class="admin-auth-showcase">
            <router-link :to="{ name: 'home' }" class="admin-auth-brand">
              <span class="admin-auth-mark">
                <q-icon name="mdi-silverware-fork-knife" />
              </span>
              <span>
                <strong>Meu Restaurante</strong>
                <small>PAINEL DO RESTAURANTE</small>
              </span>
            </router-link>

            <div class="admin-auth-copy">
              <span class="admin-auth-eyebrow">SEU NEGÓCIO, DO SEU JEITO</span>
              <h1>Um cardápio digital feito para crescer com você.</h1>
              <p>
                Cadastre seus pratos, organize categorias e compartilhe sua
                vitrine com seus clientes.
              </p>
            </div>

            <div class="admin-auth-preview" aria-hidden="true">
              <div class="admin-preview-top">
                <span class="admin-preview-dot" />
                <span>Seu restaurante online</span>
                <q-icon name="mdi-open-in-new" />
              </div>
              <div class="admin-preview-body">
                <span class="admin-preview-food">
                  <q-icon name="mdi-silverware-fork-knife" />
                </span>
                <span>
                  <strong>Cardápio sempre atualizado</strong>
                  <small>
                    Produtos, categorias e disponibilidade em um só lugar.
                  </small>
                </span>
              </div>
              <div class="admin-preview-link">
                <q-icon name="mdi-link-variant" />
                Link pronto para compartilhar
              </div>
            </div>
          </section>

          <section class="admin-auth-main">
            <div class="admin-auth-card">
              <div class="admin-auth-badge">
                <q-icon :name="modeIcon" />
                {{ modeBadge }}
              </div>
              <div class="admin-auth-heading">
                <h2>{{ title }}</h2>
                <p>{{ description }}</p>
              </div>

              <q-form class="admin-auth-form" @submit.prevent="submit">
                <template v-if="mode === 'register'">
                  <q-input
                    v-model="form.name"
                    outlined
                    dense
                    square
                    label="Seu nome"
                    autocomplete="name"
                    :rules="[
                      value => Boolean(value?.trim()) || 'Informe seu nome'
                    ]"
                  >
                    <template #prepend>
                      <q-icon name="mdi-account-outline" />
                    </template>
                  </q-input>
                  <q-input
                    v-model="form.restaurantName"
                    outlined
                    dense
                    square
                    label="Nome do restaurante"
                    autocomplete="organization"
                    :rules="[
                      value =>
                        Boolean(value?.trim()) ||
                        'Informe o nome do restaurante'
                    ]"
                  >
                    <template #prepend>
                      <q-icon name="mdi-storefront-outline" />
                    </template>
                  </q-input>
                  <q-input
                    v-model="form.restaurantPhone"
                    outlined
                    dense
                    square
                    label="WhatsApp do restaurante"
                    type="tel"
                    autocomplete="tel"
                    mask="(##) #####-####"
                    :rules="[
                      value =>
                        value?.replace(/\D/g, '').length >= 10 ||
                        'Informe um WhatsApp válido'
                    ]"
                  >
                    <template #prepend>
                      <q-icon name="mdi-whatsapp" />
                    </template>
                  </q-input>
                  <div v-if="slugPreview" class="admin-slug-preview">
                    <q-icon name="mdi-link-variant" />
                    Seu link ficará parecido com
                    <strong>/r/{{ slugPreview }}-abc12345</strong>
                  </div>
                </template>

                <q-input
                  v-if="mode !== 'reset-password'"
                  v-model="form.email"
                  outlined
                  dense
                  square
                  label="E-mail"
                  type="email"
                  autocomplete="email"
                  :rules="[
                    value =>
                      /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value || '') ||
                      'Informe um e-mail válido'
                  ]"
                >
                  <template #prepend>
                    <q-icon name="mdi-email-outline" />
                  </template>
                </q-input>

                <q-input
                  v-if="mode === 'login' || mode === 'register'"
                  v-model="form.password"
                  outlined
                  dense
                  square
                  label="Senha"
                  type="password"
                  :autocomplete="
                    mode === 'register' ? 'new-password' : 'current-password'
                  "
                  :rules="[
                    value =>
                      (mode === 'register'
                        ? Boolean(value && value.length >= 6)
                        : Boolean(value)) ||
                      (mode === 'register'
                        ? 'A senha precisa ter ao menos 6 caracteres'
                        : 'Informe sua senha')
                  ]"
                >
                  <template #prepend>
                    <q-icon name="mdi-lock-outline" />
                  </template>
                </q-input>

                <q-input
                  v-if="mode === 'reset-password'"
                  v-model="form.password"
                  outlined
                  dense
                  square
                  label="Nova senha"
                  type="password"
                  autocomplete="new-password"
                  :rules="[
                    value =>
                      Boolean(value && value.length >= 6) ||
                      'A senha precisa ter ao menos 6 caracteres'
                  ]"
                >
                  <template #prepend>
                    <q-icon name="mdi-lock-reset" />
                  </template>
                </q-input>

                <q-btn
                  unelevated
                  square
                  no-caps
                  color="primary"
                  type="submit"
                  :loading="submitting"
                  :label="submitLabel"
                  icon-right="mdi-arrow-right"
                  class="admin-auth-submit"
                />
              </q-form>

              <div v-if="mode === 'login'" class="admin-auth-links">
                <router-link :to="{ name: 'admin-forgot-password' }">
                  Esqueci minha senha
                </router-link>
                <span>
                  Ainda não tem conta?
                  <router-link :to="{ name: 'admin-register' }">
                    Criar restaurante
                  </router-link>
                </span>
              </div>
              <div v-else-if="mode === 'register'" class="admin-auth-links">
                <span>
                  Já tem uma conta?
                  <router-link :to="{ name: 'admin-login' }"
                    >Entrar</router-link
                  >
                </span>
              </div>
              <div v-else class="admin-auth-links">
                <router-link :to="{ name: 'admin-login' }">
                  Voltar para o acesso
                </router-link>
              </div>
            </div>
          </section>
        </div>
      </q-page>
    </q-page-container>
  </q-layout>
</template>

<script setup>
import { computed, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useQuasar } from 'quasar'
import useAuth from '@/composables/useAuth'

const route = useRoute()
const router = useRouter()
const $q = useQuasar()
const { login, register, sendPasswordReset, updatePassword } = useAuth()
const mode = computed(() => route.meta.authMode || 'login')
const submitting = ref(false)
const form = reactive({
  name: '',
  restaurantName: '',
  restaurantPhone: '',
  email: '',
  password: ''
})

const copy = {
  login: {
    badge: 'Acesso seguro',
    icon: 'mdi-shield-check-outline',
    title: 'Boas-vindas de volta',
    description: 'Entre para cuidar do seu cardápio digital.',
    submit: 'Entrar'
  },
  register: {
    badge: 'Novo restaurante',
    icon: 'mdi-store-plus-outline',
    title: 'Crie sua conta',
    description: 'Seu restaurante terá uma vitrine própria para compartilhar.',
    submit: 'Criar minha conta'
  },
  'forgot-password': {
    badge: 'Recuperar acesso',
    icon: 'mdi-lock-reset',
    title: 'Redefina sua senha',
    description: 'Enviaremos um link seguro para o seu e-mail.',
    submit: 'Enviar link'
  },
  'reset-password': {
    badge: 'Nova senha',
    icon: 'mdi-lock-check-outline',
    title: 'Escolha uma nova senha',
    description: 'Use ao menos 6 caracteres para proteger sua conta.',
    submit: 'Salvar nova senha'
  }
}

const modeCopy = computed(() => copy[mode.value] || copy.login)
const modeBadge = computed(() => modeCopy.value.badge)
const modeIcon = computed(() => modeCopy.value.icon)
const title = computed(() => modeCopy.value.title)
const description = computed(() => modeCopy.value.description)
const submitLabel = computed(() => modeCopy.value.submit)
const slugPreview = computed(() =>
  form.restaurantName
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '')
)

async function submit() {
  submitting.value = true
  try {
    if (mode.value === 'login') {
      await login(form)
      const redirect =
        typeof route.query.redirect === 'string' &&
        route.query.redirect.startsWith('/admin/')
          ? route.query.redirect
          : null
      await router.replace(redirect || { name: 'admin-products' })
      return
    }

    if (mode.value === 'register') {
      const result = await register({
        ...form,
        restaurantSlug: slugPreview.value,
        restaurantPhone: form.restaurantPhone
      })
      if (result.session) {
        await router.replace({ name: 'admin-products' })
      } else {
        $q.notify({
          type: 'positive',
          message:
            'Conta criada. Confirme seu e-mail e entre para gerenciar o restaurante.'
        })
        await router.replace({ name: 'admin-login' })
      }
      return
    }

    if (mode.value === 'forgot-password') {
      await sendPasswordReset(form.email)
      $q.notify({
        type: 'positive',
        message:
          'Se o e-mail estiver cadastrado, enviaremos o link de redefinição.'
      })
      return
    }

    await updatePassword(form.password)
    $q.notify({
      type: 'positive',
      message: 'Senha atualizada. Entre com sua nova senha.'
    })
    await router.replace({ name: 'admin-login' })
  } catch (error) {
    $q.notify({
      type: 'negative',
      message: error.message || 'Não foi possível concluir a solicitação.'
    })
  } finally {
    submitting.value = false
  }
}
</script>
