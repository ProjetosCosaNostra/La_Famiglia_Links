# Prensa Clara — correção do desvio de site e internacionalização do ORIGINAL (14/12/2026)

## Incidente PRCL-SITE-20261214-01

**Motivo da reprovação pelo titular:** foi criado um site paralelo, genérico, na branch `work/prensa-clara-r59r10-privacy-support-20261214` do repositório `ProjetosCosaNostra/blackgold-toolworks`, em `ProvaDeEstampa/site`, apesar de já existir o site industrial da Prensa Clara hospedado via Cloudflare Pages. A página de prévia nova foi expressamente REPROVADA em 14/12/2026. **NÃO utilizar, promover, publicar ou tratar essa candidata como baseline.** A rejeição não autoriza apagar histórico.

**Fonte da verdade para o SITE:**
- Repositório **existente**: `ProjetosCosaNostra/La_Famiglia_Links`.
- Baseline recuperado: branch `work/prensa-clara-v2-cloudflare-industrial-20261213`, commit `e79926b2e7c02137d1fe157c7a9055abd55d3acf`.
- Diretório oficial: `prensa-clara/` (home `index.html`, `privacidade.html`, `suporte.html`, `404.html`, `assets/style.css`, `_headers`).
- Projeto já existente Cloudflare Pages: `prensa-clara-blackgold`, destino informado pelo histórico `https://prensa-clara-blackgold.pages.dev/`. **Verificação de URL pública não disponível nesta sessão**, portanto não marcar redeploy nem disponibilidade atual como comprovados.
- Identidade: **grafite industrial + laranja + fotos reais de produção + logo PC**, preservar.
- Contato existente: `projetoscosanostra@gmail.com`; preservado no site, sem alterar destinatário.
- Nesta correção, **não criar site novo, não substituir identidade e não alterar diretórios de outras aplicações**.

## Correção implementada nesta branch CANDIDATA

`fix/prensa-clara-site-original-i18n-20261214`

1. Preservados integralmente os quatro HTML originais em português; adição apenas de duas tags `<script defer ...>` por HTML.
2. Novos arquivos em `prensa-clara/assets/`:
   - `i18n-core.js`: preferência manual persistida, leitura de navegador, fallback EN, troca de idioma, títulos/metadados, links internos, acesso por teclado e seletor visível; sem fetch/analytics.
   - `i18n-home.js`, `i18n-privacy.js`, `i18n-support.js`, `i18n-404.js`: traduções EN e ES das frases originais PT-BR.
3. CSS industrial **preservado byte a byte até o marcador** `/* PRCL-I18N:`; somente adicionado estilo isolado do seletor.
4. Cloudflare `_headers` alterado somente de `script-src 'none'` para `script-src 'self'`, para carregar arquivos JS de tradução locais; nenhum script remoto foi incluído.
5. Links limpos Cloudflare `/suporte` e `/privacidade` continuam; na prévia `file://` passam a apontar corretamente para `suporte.html`/`privacidade.html`.
6. Testes antirregressão em `tests/test_prensa_clara_existing_site_i18n.py`: comparar SHA do blob de cada HTML ORIGINAL após retirar apenas as tags dos scripts, CSS pré-addendum idêntico, CSP, traduções PT/EN/ES, rotas e contato.
7. Não houve operação de Cloudflare deploy, de Microsoft Store nem mudança em EXE/MSIX.

## Normas respeitadas

- BGECO-GOV-V2.16: ativo próprio PT-BR/EN/ES, detecção + escolha persistente e fallback EN, sem usar novos links institucionais inventados.
- BG-GOV-UMS-002 V3.0: REUSE-FIRST, proteger baseline, reprovação invalida candidata, não declarar deploy/teste sem prova.
- Site original é o produto de referência. Branch candidata exige aprovação humana visual antes de publicar.

## App Windows — sem Sandbox obrigatório

A execução de desenvolvimento pode ser realizada **diretamente no Windows do titular** com EXE R59R1 já aprovado, preservando:
- `PrensaClara.exe` SHA256 `73acc822e1d3fae4b51854381bd2412090b71476dcaeffcfc663b827a3c815c8`;
- execução com `LOCALAPPDATA` isolado (dados fictícios, sem ler pedidos reais), e sem alterar/desabilitar Smart App Control/WDAC;
- se política do próprio Windows bloquear a execução, registrar o erro verdadeiro, não desativar segurança para forçar PASS.

**Não confundir este EXE QA com o MSIX de desenvolvimento sem assinatura:** no Sandbox, a cópia R59R6 instalou, mas o SAC impediu a execução (eventos 3033/3077). A execução do EXE R59R1 direto no Windows ainda requer resultado do comando do usuário.

## Estado verificado / próximo passo

- SITE: arquivos multilíngues **versionados em branch candidata** no GitHub; sem deploy do site aprovado.
- Código JS/dicionários: análise estática de sintaxe e cobertura via GitHub; testes Python locais/visuais ainda dependem de execução no Windows.
- Aprovação visual do titular: PENDENTE.
- Próxima ação única: rodar 9 testes, abrir prévia da **pasta original do site** e executar o EXE aprovado diretamente no Windows com dados isolados.
- Somente após aceite e teste da URL HTTPS atualizar o projeto Cloudflare Pages EXISTENTE, não criar outro.
