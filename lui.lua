-- lui.lua

-- ======================
-- Utils
-- ======================
local function is_array(t)
  if type(t) ~= "table" then return false end
  local i = 1
  for _ in pairs(t) do
    if t[i] == nil then return false end
    i = i + 1
  end
  return true
end

-- ======================
-- Self-closing tags
-- ======================
local SELF_CLOSING = {
  img = true,
  input = true,
  br = true,
  hr = true,
  meta = true,
  link = true,
  source = true,
  track = true,
  col = true,
  area = true,
  base = true
}

-- ======================
-- Element factory
-- ======================
local function create_element(tag, props, children)
  return {
    tag = tag,
    props = props or {},
    children = children or {}
  }
end

-- ======================
-- Render
-- ======================
local function render(node)
  -- texto
  if type(node) == "string" then
    return node
  end

  -- componente (função)
  if type(node) == "function" then
    return render(node())
  end

  local html = "<" .. node.tag

  -- props → atributos
  for k, v in pairs(node.props) do
    if v ~= nil then
      html = html .. " " .. k .. '="' .. tostring(v) .. '"'
    end
  end

  -- self-closing
  if SELF_CLOSING[node.tag] then
    return html .. " />"
  end

  html = html .. ">"

  for _, child in ipairs(node.children) do
    html = html .. render(child)
  end

  html = html .. "</" .. node.tag .. ">"

  return html
end

-- ======================
-- Tag builder
-- ======================
local function tag(name)
  return function(a, b)
    local props = {}
    local children = {}

    -- Se 'a' for nil ou for uma tabela vazia e quisermos suportar chamada sem nada (ex: UI.br())
    if a == nil then
      -- Sem props, sem children
    elseif type(a) == "table" and not is_array(a) then
      -- a = props (é uma tabela, mas não é um array)
      props = a
      if b then
        if type(b) == "table" then
          children = b
        else
          children = { b }
        end
      end
    elseif type(a) == "table" and is_array(a) then
      -- a = children (é um array puro)
      children = a
    elseif type(a) == "string" then
      -- a = sempre class name quando for string
      props = { class = a }
      if b then
        if type(b) == "table" and not is_array(b) then
          -- b = props extras (ex: { onclick = "..." })
          for k, v in pairs(b) do
            props[k] = v
          end
        elseif type(b) == "table" and is_array(b) then
          -- b = children
          children = b
        else
          children = { b }
        end
      end
    end

    local normalized = {}
    for _, c in ipairs(children or {}) do
      table.insert(normalized, c)
    end

    local el = create_element(name, props, normalized)

    -- Retorna uma tabela que pode ser chamada como função (call metamethod) para encadear children
    return setmetatable(el, {
      __call = function(self, new_children)
        if type(new_children) == "table" then
          for _, c in ipairs(new_children) do
            table.insert(self.children, c)
          end
        elseif new_children ~= nil then
          table.insert(self.children, new_children)
        end
        return self
      end
    })
  end
end

-- ======================
-- UI root
-- ======================
local LUI = setmetatable({}, {
  __call = function(_, tree)
    return {
      render = function()
        -- Se 'tree' for um array (encadeamento múltiplo no root), iteramos
        if is_array(tree) then
          local html = ""
          for _, node in ipairs(tree) do
            html = html .. render(node)
          end
          return html
        end
        -- Caso contrário, renderizamos o nó raiz normalmente
        return render(tree)
      end
    }
  end
})

-- ======================
-- Tags
-- ======================
local tags = {
  -- Estruturais
  "html", "head", "body", "title", "meta", "link", "style", "script",
  
  -- Blocos e Layout
  "div", "span", "header", "footer", "main", "section", "article", "aside", "nav",
  
  -- Textos
  "h1", "h2", "h3", "h4", "h5", "h6", "p", "b", "strong", "i", "em", "u", "mark", "small", "del", "ins", "sub", "sup",
  "blockquote", "q", "abbr", "address", "cite", "code", "pre", "br", "hr",
  
  -- Listas
  "ul", "ol", "li", "dl", "dt", "dd",
  
  -- Links e Mídia
  "a", "img", "audio", "video", "source", "track", "canvas", "svg", "path", "g", "circle", "rect", "line", "polygon", "polyline", "iframe", "figure", "figcaption",
  
  -- Tabelas
  "table", "caption", "thead", "tbody", "tfoot", "tr", "th", "td", "col", "colgroup",
  
  -- Formulários e Interação
  "form", "input", "button", "select", "optgroup", "option", "textarea", "label", "fieldset", "legend", "datalist", "output", "progress", "meter", "details", "summary", "dialog", "template"
}

for _, t in ipairs(tags) do
  LUI[t] = tag(t)
end

-- ======================
-- Component helper
-- ======================
function LUI.component(fn)
  return function(props)
    return function(children)
      props = props or {}
      props.children = children or {}
      return function()
        return fn(props)
      end
    end
  end
end

-- ======================
-- GLOBAL (opcional)
-- ======================
_G.LUI = LUI
