# Prensa Clara V2 — site institucional Cloudflare Pages
Revisão: 13/12/2026 · Autor: BlackGold Toolworks
**Status 13/12/2026: o usuário publicou no Cloudflare Pages (deploy completo), mas o smoke HTTP falhou em privacidade por loop de redirecionamento. Corrigido no código-fonte; redeploy na conta existente pendente.**

## Decisões de design
A primeira versão, no GitHub Pages, foi reprovada: estética genérica, camisetas ilustradas e hospedagem no provedor errado.
Esta V2 é integralmente nova, sem aproveitar a página antiga:
- comunicação visual industrial em grafite, cinza técnico e laranja de alta visibilidade;
- hero fotográfico de processo real (fotografia licenciada gratuitamente pela Unsplash), sem mockup falso do aplicativo;
- benefícios reais para estamparias: pedidos, provas frente/costas, revisões, aprovação, lotes, ficha, PNG 300 PPI;
- conteúdo comercial que não inventa depoimentos, preços, número de clientes, downloads ou publicação na Microsoft Store;
- navegação desktop e celular, menu móvel nativo, FAQ com `details`, foco visível, redução de animação, atributos aria;
- política e suporte com a mesma identidade visual;
- cabeçalhos de segurança `_headers`, URLs limpas nativas do Cloudflare (sem `_redirects`) e página `404.html`;
- site estático sem JavaScript, formulários, cookies próprios de rastreamento ou dependências npm no navegador.

## Imagens e licença
Fotografias externas usadas somente como contexto de produção:
1. Hero, Anthony Roberts (Unsplash): https://unsplash.com/photos/close-up-of-a-screen-printing-machine-in-a-workshop-jLeyoMEVKG4
2. Oficina, Anthony Roberts (Unsplash): https://unsplash.com/photos/a-man-working-in-a-factory-7sYxuBOMyQ0
Ambas publicadas como Free to use under the Unsplash License (consulta 13/12/2026). Crédito visual e links nas respectivas seções. Não são capturas reais da Prensa Clara e não devem substituir screenshots obrigatórias da Microsoft Store.

## Fonte e branch
Repositório público: `ProjetosCosaNostra/La_Famiglia_Links`
Branch separada: `work/prensa-clara-v2-cloudflare-industrial-20261213`
Raiz de deployment: `prensa-clara/`
Todos os arquivos de site da V2 estão nesta pasta. `tools/PRCL_SITE_CLOUDFLARE_V2_PUBLICAR_VSCODE.ps1` é apenas o script de publicação.

### Como publicar sem ZIP e sem usar o site antigo
No terminal PowerShell do VS Code:
1. O usuário já criou a pasta isolada `E:\BlackGold_Toolworks\PRENSA_CLARA_SITE_CLOUDFLARE_V2`; nela, com o Git limpo e a branch correta, atualizar **por fast-forward** até o commit de correção. Não fazer clone novo, reset, nem descartar alterações.
2. Executar o script `tools/PRCL_SITE_CLOUDFLARE_V2_PUBLICAR_VSCODE.ps1` pelo PowerShell, passando `-Root` da cópia.
3. O script valida arquivos, branch e working tree, verifica autenticação via `npx wrangler@4 whoami` e abre o fluxo oficial de login caso necessário.
4. **Projeto Cloudflare `prensa-clara-blackgold` já criado com sucesso.** No reparo usar `-ExistingProject` e manter o mesmo nome; não executar novamente `pages project create`.
5. Publica `prensa-clara/` como diretório raiz do site no Cloudflare Pages via Direct Upload.
6. Confirma HTTP 200 e marcadores reais em home, privacidade e suporte; só então exibe `PRCL_SITE_CLOUDFLARE: PUBLICADO_E_VALIDADO`.

Endereço previsto (só usar quando o deploy retornar PASS):
- Home: `https://prensa-clara-blackgold.pages.dev/`
- Privacidade: `https://prensa-clara-blackgold.pages.dev/privacidade` (Cloudflare aceita também a forma `.html`, que redireciona automaticamente)
- Suporte: `https://prensa-clara-blackgold.pages.dev/suporte` (Cloudflare aceita também a forma `.html`)

**Não substituir URLs da Microsoft Store até o REDEPLOY responder 200 para home, privacidade e suporte.**
O site antigo em GitHub Pages continua temporariamente acessível para não quebrar a URL de privacidade já compartilhada. Não promover a V2 ao antigo GitHub Pages. Após conferir a V2 na Cloudflare, retirar ou redirecionar a versão antiga de maneira controlada.

## Escopo e preservação
- Zero alterações em EXE, MSIX ou código do aplicativo Windows; testes R5.7/R5.8R2 preservados.
- Zero alterações em projetos existentes Cloudflare. Criação de novo projeto isolado.
- Sem compra de assinatura, sem usar serviços automatizados de navegador pagos.
- A V2 é apenas site público informativo; não cria conta, não vende licenças e não armazena pedidos.
- Não contém imagens sintéticas representadas como capturas do produto.
- A Microsoft Store ainda exige screenshots **reais** do aplicativo e preenchimento restante de Properties/Listing/Price/Age ratings.

## Cloudflare docs
https://developers.cloudflare.com/pages/get-started/direct-upload/
https://developers.cloudflare.com/workers/wrangler/commands/pages/
https://developers.cloudflare.com/pages/platform/headers/
https://developers.cloudflare.com/pages/configuration/redirects/

## Diagnóstico do primeiro deploy (log Windows real)
- Wrangler 4.173.1 autenticado na conta Cloudflare do usuário; `pages project create prensa-clara-blackgold` PASS.
- `pages deploy` informou `Uploaded 6 files` e `Deployment complete` com URL de preview `https://c1d1d558.prensa-clara-blackgold.pages.dev`.
- Smoke: HOME PASS, `privacidade.html` falhou após 6 tentativas; o script relatou `PUBLICACAO_CLOUDFLARE_FALHOU` apesar de deploy já concluído.
- Causa: Cloudflare Pages remove `.html` automaticamente, enquanto `_redirects` criava `/privacidade -> /privacidade.html` e `/suporte -> /suporte.html` (ciclo). Documentação: https://developers.cloudflare.com/pages/configuration/serving-pages/ e https://developers.cloudflare.com/pages/configuration/redirects/.
- Correção: arquivo `_redirects` excluído da branch; links HTML usam `/privacidade` e `/suporte`; publicador recusa `_redirects` residual e verifica as quatro rotas das duas páginas (sem extensão e com `.html`).
- **Somente redeploy é necessário.** No próximo uso, projeto já existente -> passar `-ExistingProject`. Não criar outro projeto Cloudflare, não repetir o clone, não alterar o MSIX.
