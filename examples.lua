local UI = _G.LUI or LUI

-- 🔹 1. Self-closing
local ex1 = UI {
  UI.div("p-4") {
    UI.img { src = "logo.png", class = "w-32" },
    UI.br(),
    UI.input { type = "text", placeholder = "Digite aqui..." }
  }
}

print(ex1:render())

-- 🔹 2. Componente simples
local Card = UI.component(function(props)
  return UI.div({ class = "p-4 rounded shadow" }) {
    UI.h1("font-bold") { props.title },
    UI.p { props.content }
  }
end)

local ex2 = UI {
  Card({ title = "Card 1", content = "Conteúdo aqui" })()
}

print(ex2:render())

-- 🔹 3. Componente com children
local Box = UI.component(function(props)
  return UI.div({ class = "p-2 border" }) {
    table.unpack(props.children)
  }
end)

local ex3 = UI {
  Box() {
    UI.h1 { "Dentro do Box" },
    UI.p { "conteúdo interno" }
  }
}

print(ex3:render())

-- 🔹 4. Componente mais complexo (tipo UI real)
local Button = UI.component(function(props)
  local class = props.class or "px-4 py-2 rounded bg-blue-500 text-white"

  return UI.button({
    class = class,
    onclick = props.onclick
  }) {
    props.label or "Botão"
  }
end)

local ex4 = UI {
  UI.section("p-6") {
    UI.h1("text-xl") { "Dashboard" },

    UI.div("flex gap-2") {
      Button({ label = "Salvar" })(),
      Button({
        label = "Cancelar",
        class = "px-4 py-2 rounded border"
      })()
    }
  }
}

print(ex4:render())

-- 🔹 5. Componente de Tabela com Renderização de Lista (Iteração)
local Table = UI.component(function(props)
  local headers = props.headers or {}
  local rows = props.rows or {}

  local thElements = {}
  for _, h in ipairs(headers) do
    table.insert(thElements, UI.th("px-4 py-2 border bg-gray-100 font-bold") { h })
  end

  local trElements = {}
  for _, row in ipairs(rows) do
    local tdElements = {}
    for _, cell in ipairs(row) do
      table.insert(tdElements, UI.td("px-4 py-2 border") { tostring(cell) })
    end
    table.insert(trElements, UI.tr("hover:bg-gray-50") { table.unpack(tdElements) })
  end

  return UI.table("w-full border-collapse shadow-sm") {
    UI.thead() { UI.tr() { table.unpack(thElements) } },
    UI.tbody() { table.unpack(trElements) }
  }
end)

local ex5 = UI {
  UI.div("p-6") {
    UI.h2("text-lg font-semibold mb-4") { "Lista de Usuários" },
    Table({
      headers = { "ID", "Nome", "Cargo" },
      rows = {
        { 1, "Alice", "Admin" },
        { 2, "Bob", "Moderador" },
        { 3, "Charlie", "Membro" }
      }
    })()
  }
}

print(ex5:render())

-- 🔹 6. Componente de Modal Aninhado (Composição Complexa)
local Modal = UI.component(function(props)
  if not props.isOpen then return "" end

  return UI.div("fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-50 transition-opacity duration-300 ease-out") {
    -- Container do Modal com animação de entrada (exemplo usando classes que simulam scale-in)
    UI.div("bg-white dark:bg-gray-900 rounded-2xl shadow-2xl w-full max-w-md mx-4 overflow-hidden border border-gray-200/50 dark:border-gray-800 transform transition-all duration-300 scale-100 opacity-100") {
      -- Header
      UI.div("px-6 py-4 border-b border-gray-100 dark:border-gray-800 flex justify-between items-center bg-gray-50/50 dark:bg-gray-900/50") {
        UI.h3("font-semibold text-lg text-gray-900 dark:text-gray-100 tracking-tight") {
          props.title or "Modal"
        },
        -- Botão de fechar moderno (circle hover)
        UI.button("text-gray-400 hover:text-red-500 hover:bg-red-50 dark:hover:bg-red-500/10 p-2 rounded-full transition-colors duration-200 focus:outline-none focus:ring-2 focus:ring-red-500/50", { onclick = props.onClose }) {
          -- Ícone/“X” (simples)
          UI.span("text-sm font-bold leading-none") { "✕" }
        }
      },

      -- Body
      UI.div("px-6 py-5 text-gray-600 dark:text-gray-300 text-sm leading-relaxed") {
        table.unpack(props.children)
      },

      -- Footer
      UI.div("px-6 py-4 border-t border-gray-100 dark:border-gray-800 bg-gray-50/80 dark:bg-gray-900/80 flex justify-end gap-3 items-center") {
        -- Botão Cancelar (ghost/outline)
        Button({
          label = "Cancelar",
          class = "px-5 py-2.5 text-sm font-medium text-gray-700 bg-white rounded-xl border border-gray-300 shadow-sm transition-all duration-200 hover:bg-gray-50 hover:text-gray-900 focus:outline-none focus:ring-2 focus:ring-gray-200"
        })(),
        -- Botão Confirmar (primário)
        Button({
          label = "Confirmar",
          class = "px-5 py-2.5 text-sm font-medium text-white bg-blue-600 rounded-xl shadow-sm transition-all duration-200 hover:bg-blue-700 hover:shadow-md hover:-translate-y-0.5 focus:outline-none focus:ring-2 focus:ring-blue-500/50 active:scale-95"
        })()
      }
    }
  }
end)

local ex6 = UI {
  Modal({
    isOpen = true,
    title = "Confirmar Exclusão",
    onClose = "alert('Modal fechado')"
  }) {
    UI.p() { "Você tem certeza que deseja excluir este item? Esta ação não pode ser desfeita." },
    UI.br(),
    UI.p("text-sm text-red-500") { "Aviso: Isso apagará todos os dados vinculados." }
  }
}

print(ex6:render())
