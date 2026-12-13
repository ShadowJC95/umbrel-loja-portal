# Finanças do Casal no Umbrel

A app instala-se pela mesma loja da comunidade do Portal Cardosoft (a "Cardosoft App Store", repositório
`umbrel-loja-portal` no GitHub, id de loja `portal`). Funciona da mesma forma: **não há código nem dados no
GitHub**, só o manifesto. O `instalar-umbrel.ps1` copia a app publicada, com o [`docker/Dockerfile`](docker/Dockerfile),
para `app-data/portal-financas/data/app` no Umbrel, e cada arranque da app constrói a imagem a partir daí.

| Ficheiro (em `umbrel-loja/portal-financas/`) | Para que serve |
|---|---|
| `umbrel-app.yml` | Nome, versão, ícone e porta (5081). |
| `docker-compose.yml` | Como o Umbrel corre o contentor. Sem o login do Umbrel à frente: a app tem contas próprias. |
| `icon.svg` | Ícone. |
| `data/LEIA-ME.txt` | Garante que a pasta de dados existe, com o dono certo. |

## Instalar de raiz

1. **Código para o Umbrel.** Na pasta do projeto:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\deploy\instalar-umbrel.ps1
   ```
   Pede a password do Umbrel duas vezes (scp e ssh; o sudo pode pedi-la também). No fim tem de aparecer
   "Verificação: o build da app funciona."
2. **Manifesto para a loja.** No GitHub, no repositório `umbrel-loja-portal`: **Add file > Upload files** e arrasta
   a pasta `deploy/umbrel-loja/portal-financas` inteira (fica `portal-financas/` ao lado de `portal-gestao/`).
3. **Instalar.** Ao fim de alguns minutos: App Store > Cardosoft App Store > Finanças do Casal > Install.
   Se instalares antes do passo 1, falha por não ter o código: corre o script e carrega em **Start**.

- **Endereço:** em casa `http://umbrel.local:5081`; com o Tailscale, `http://umbrel:5081`.
- **Dados:** `app-data/portal-financas/data` no Umbrel: `db/` (SQLite), `keys/` (sessões) e `app/` (código).
  Desinstalar a app apaga-os.
- **Fechar o registo:** depois de criarem as duas contas, muda `Auth__AllowRegistration` para `"false"` no
  `docker-compose.yml`, sobe o `version` e volta a enviar a pasta para o GitHub (o Umbrel mostra **Update**).

## Atualizar depois de mudar o código

1. `powershell -ExecutionPolicy Bypass -File .\deploy\instalar-umbrel.ps1`
2. No Umbrel, botão direito na app > **Restart**. Os dados ficam e as migrações correm sozinhas.

## Instalar no telemóvel (PWA)

O telemóvel só deixa instalar a app em **HTTPS**. Em `http://umbrel.local:5081` funciona no browser, mas sem
"Adicionar ao ecrã principal" como app. Para HTTPS, com o Tailscale no Umbrel e nos telemóveis, ativa o HTTPS
na consola do Tailscale (DNS > HTTPS Certificates) e expõe a porta com `tailscale serve`; a app fica em
`https://umbrel.<a-tua-tailnet>.ts.net`.
