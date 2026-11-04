# 0003 — Firebase como servidor, com projetos dev e prod separados

**Status:** aceita (2026-11-01)

## Contexto
O app precisa de login, sincronização em tempo real entre celulares, cache offline e notificação push. Não queremos programar nem hospedar servidor. A Videoteca ensinou a ter uma instância dev isolada, em que agentes e testes nunca tocam a produção.

## Decisão
- **Firebase** como BaaS (Backend as a Service, servidor pronto): Authentication com Google, **Cloud Firestore** (região `southamerica-east1`, São Paulo), **Security Rules**, Cloud Messaging (FCM) e Cloud Functions (só na fase 11).
- **Dois projetos:** `lista-da-casa-dev` (testes e agentes) e `lista-da-casa-prod` (família). Mais o **Emulator Suite** no PC, para desenvolver e para os testes automáticos das regras.
- O prod só recebe deploy (regras, functions, build) com confirmação explícita do usuário.
- Cada casa é um documento separado (`households/{casaId}`), isolado das outras pelas Security Rules (multi-tenant: vários clientes no mesmo banco). O campo `plano` da casa só o servidor grava.
- Toda coleção nova ganha regra e teste de regra: membro pode, quem é de fora não pode.
- Usuários de teste existem só no emulador: um dono da casa, um membro e um de fora.
- Plano **Spark** (grátis) até a fase 10. Plano **Blaze** (pede cartão, mesma cota grátis) só no prod, a partir da fase 11, com alerta de orçamento no Google Cloud.

Alternativa considerada e descartada: **sem servidor externo**, com os dados no celular sincronizando com um PC da casa via Tailscale (~80–150 MB de RAM no PC). Descartada porque o PC precisaria ficar ligado e porque o Firebase permite abrir o app para outras famílias no futuro sem refazer o banco. Também descartados: Supabase (offline menos maduro no Flutter) e servidor próprio (custo e manutenção).

## Consequências
- Dependência do Google; migrar depois seria trabalhoso. Aceito pela simplicidade.
- As chaves do `firebase_options.dart` vão dentro do app e não são segredo; a segurança está nas Security Rules, que por isso têm testes automáticos.
- O Emulator Suite exige JDK 21 instalado.
- A conta de cobrança (Blaze) só entra na fase 11.
