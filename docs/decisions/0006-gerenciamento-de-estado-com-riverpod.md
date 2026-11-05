# 0006 — Gerenciamento de estado com Riverpod

**Status:** aceita (2026-11-04)

## Contexto
O app vai mostrar dados que mudam sozinhos (listas e itens chegando do Firestore em tempo real, cache offline, usuário logado) em várias telas ao mesmo tempo. As camadas de `lib/` (`domain` → `application` → `infrastructure` → `presentation`) exigem que a tela não conheça o Firebase e que os testes troquem a infraestrutura por versões falsas.

## Decisão
- **Riverpod (`flutter_riverpod` 3.x, sem geração de código)**: providers declarados à mão, sem `build_runner`, para manter o build simples no Windows.
- **A camada `application` declara as interfaces e os providers**; a implementação concreta vem da `infrastructure` e é ligada em `main.dart` com `ProviderScope(overrides: …)`. Assim a `application` não importa a `infrastructure`, e o teste liga um falso no mesmo ponto.
- **Streams do Firestore viram `StreamProvider`** e leituras únicas viram `FutureProvider`; a tela trata os três estados com `AsyncValue.when` (carregando, erro, dado), o que encaixa com o requisito de estados vazio/carregando/erro do MASTER.
- **Descartadas:** Bloc, porque exige mais código repetitivo (eventos, estados, classes) para o mesmo resultado num app pequeno; Provider, porque depende do `BuildContext` e não tem os tipos assíncronos prontos.

## Consequências
- Primeiro exemplo do padrão: a versão do app na tela "Sobre" (`AppVersionSource` na `application`, `PackageInfoAppVersionSource` na `infrastructure`).
- Provider que não foi ligado em `main.dart` lança erro claro na primeira leitura, em vez de usar um valor padrão silencioso.
- Se o número de providers crescer muito, reavaliar a geração de código (`riverpod_generator`) num ADR novo.
