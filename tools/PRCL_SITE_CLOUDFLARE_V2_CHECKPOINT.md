# Prensa Clara V2 — site institucional Cloudflare Pages
Revisão: 13/12/2026 · Autor: BlackGold Toolworks
**Status: código pronto e validado; ainda não foi enviado à conta Cloudflare.**

## Decisões de design
A primeira versão, no GitHub Pages, foi reprovada: estética genérica, camisetas ilustradas e hospedagem no provedor errado.
Esta V2 é integralmente nova, sem aproveitar a página antiga:
- comunicação visual industrial em grafite, cinza técnico e laranja de alta visibilidade;
- hero fotográfico de processo real (fotografia licenciada gratuitamente pela Unsplash), sem mockup falso do aplicativo;
- benefícios reais para estamparias: pedidos, provas frente/costas, revisões, aprovação, lotes, ficha, PNG 300 PPI;
- conteúdo comercial que não inventa depoimentos, preços, número de clientes, downloads ou publicação na Microsoft Store;
- navegação desktop e celular, menu móvel nativo, FAQ com `details`, foco visível, redução de animação, atributos aria;
- política e suporte com a mesma identidade visual;
- cabeçalhos de segurança `_headers`, redirecionamentos `_redirects`, página `404.html`;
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
1. Fazer clone esparso da branch V2 para pasta isolada `E:\BlackGold_Toolworks\PRENSA_CLARA_SITE_CLOUDFLARE_V2` (ou atualizar uma cópia limpa daquela branch).
2. Executar o script `tools/PRCL_SITE_CLOUDFLARE_V2_PUBLICAR_VSCODE.ps1` pelo PowerShell, passando `-Root` da cópia.
3. O script valida arquivos, branch e working tree, verifica autenticação via `npx wrangler@4 whoami` e abre o fluxo oficial de login caso necessário.
4. Se não for especificado `-ExistingProject`, cria novo projeto separado `prensa-clara-blackgold`. Se já existir, bloqueia para evitar sobrescrita não autorizada.
5. Publica `prensa-clara/` como diretório raiz do site no Cloudflare Pages via Direct Upload.
6. Confirma HTTP 200 e marcadores reais em home, privacidade e suporte; só então exibe `PRCL_SITE_CLOUDFLARE: PUBLICADO_E_VALIDADO`.

Endereço previsto (só usar quando o deploy retornar PASS):
- Home: `https://prensa-clara-blackgold.pages.dev/`
- Privacidade: `https://prensa-clara-blackgold.pages.dev/privacidade.html`
- Suporte: `https://prensa-clara-blackgold.pages.dev/suporte.html`

**Não preencher URLs previstas na Microsoft Store antes da publicação.**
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
