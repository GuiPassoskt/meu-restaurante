# Meu Restaurante

Aplicativo de cardápio e pedidos criado com Quasar 2, Vue 3, Vite e Supabase.

## Desenvolvimento local

```powershell
npm install
npm run dev
```

As chaves de acesso ficam em `.env`, que é ignorado pelo Git. Para configurar um novo
ambiente, copie `.env.example` para `.env` e preencha `QCLI_SUPABASE_URL` e
`QCLI_SUPABASE_ANON_KEY` com os valores do projeto Supabase.

## Banco de dados

No SQL Editor do Supabase, aplique as migrações nesta ordem:

1. `supabase/migrations/20261217130000_create_restaurant_schema.sql`
2. `supabase/migrations/20261217140000_cart_checkout_rpc_and_seed.sql`
3. `supabase/migrations/20261217150000_order_tracking.sql`
4. `supabase/migrations/20261217160000_restaurant_admin_multitenant.sql`
5. `supabase/migrations/20261217161000_fix_admin_table_permissions.sql`

O painel administrativo fica em `/admin/login`. Cada cadastro de proprietário cria
um restaurante próprio no banco, com categorias, produtos e imagens isolados por
proprietário. O link público do cardápio segue o formato `/r/{slug}` e pode ser
copiado no painel. A quarta migração precisa ser aplicada no SQL Editor do Supabase
antes de habilitar o cadastro e o gerenciamento do catálogo.
Se já aplicou as quatro primeiras migrações, aplique também a quinta para liberar
as consultas administrativas de categorias e produtos.

A segunda migração inclui dados iniciais do cardápio, funções RPC para sincronizar a
sacola e registrar pedidos, além de restringir o acesso direto às tabelas de carrinhos
e pedidos. O ID UUID da sacola atua como identificador de acesso para o fluxo público.
A terceira migração disponibiliza a consulta pública do status do pedido por seu UUID,
retornando somente o andamento, itens e valores necessários para a página de rastreio,
sem expor os dados pessoais do cliente. Como o app não exige login, o UUID do pedido
funciona como identificador do link de acompanhamento; compartilhe o link somente com
quem deve consultar o status e o resumo.

O catálogo carregado do banco substitui os dados locais de demonstração. Se as tabelas
estiverem vazias, cadastre categorias e produtos no Supabase antes de publicar o app.
