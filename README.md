# LUI

LUI é uma lib em **Lua** focada em construir UI com **HTML** usando uma DSL simples: você escreve árvores de elementos em Lua e renderiza pra string HTML.

## Ideia

- Tags viram funções: `LUI.div(...)`, `LUI.h1(...)`, `LUI.img(...)`…
- `props` viram atributos HTML
- `children` viram conteúdo interno
- Render final: `:render()`

## Instalação

Sem drama: copie o arquivo [lui.lua](./lui.lua) pro seu projeto e carregue do jeito que você preferir.

Depois de carregar, a lib fica disponível como `_G.LUI`.

## Uso rápido

```lua
local UI = _G.LUI

local page = UI {
  UI.div("p-6") {
    UI.h1("text-xl font-bold") { "Olá, LUI" },
    UI.p { "HTML a partir de Lua, sem sofrimento." },
    UI.br(),
    UI.a({ href = "https://example.com", target = "_blank" }) { "Ir pro link" }
  }
}

print(page:render())
```

## Como as chamadas funcionam

### 1) Props (atributos)

Qualquer tabela “normal” vira atributos:

```lua
UI.a({ href = "/docs", target = "_blank" }) { "Docs" }
```

Gera:

```html
<a href="/docs" target="_blank">Docs</a>
```

### 2) Children (conteúdo)

Children normalmente é um array:

```lua
UI.div() {
  UI.h2() { "Título" },
  UI.p() { "Texto" }
}
```

### 3) Atalho de class

Se o primeiro argumento for string, ele vira `class`:

```lua
UI.div("container mx-auto") {
  UI.p("text-sm opacity-80") { "Classes no estilo utilitário" }
}
```

### 4) Tags self-closing

Algumas tags são renderizadas como self-closing (por exemplo: `img`, `input`, `br`, `hr`, `meta`, `link`…):

```lua
UI.img { src = "logo.png", class = "w-10 h-10" }
UI.br()
UI.input { type = "text", placeholder = "Digite aqui..." }
```

Gera:

```html
<img src="logo.png" class="w-10 h-10" />
<br />
<input type="text" placeholder="Digite aqui..." />
```

## Componentes

Componentes são funções com `props` (e opcionalmente `children`) que retornam uma árvore LUI.

```lua
local UI = _G.LUI

local Card = UI.component(function(props)
  return UI.div({ class = "p-4 rounded shadow" }) {
    UI.h2("font-semibold") { props.title or "Sem título" },
    UI.p("opacity-80") { props.content or "" },
    UI.div("mt-3") { table.unpack(props.children or {}) }
  }
end)

local page = UI {
  Card({ title = "Card 1", content = "Conteúdo aqui" }) {
    UI.a({ href = "/mais" }) { "Ver mais" }
  }
}

print(page:render())
```

## Dicas

- Strings são inseridas como texto “cru” (sem escape). Se você colocar conteúdo vindo de usuário, sanitize/escape antes.
- Você pode montar listas/loops criando arrays Lua e usando `table.insert`/`table.unpack`.

## Exemplos

Veja [examples.lua](./examples.lua) para uma coleção de exemplos prontos (self-closing, componentes, tabela, modal, etc.).
