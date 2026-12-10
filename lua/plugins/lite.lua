local lite = require("config.lite")

if not lite.enabled then
  return {}
end

return {
  -- Sin instalación automática de LSPs ni herramientas en VPS pequeños.
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },

  -- Evita descargar el binario de preview en modo lite.
  { "iamcco/markdown-preview.nvim", enabled = false },
}
