-- Atajos personales. <leader> es la barra espaciadora.
local map = vim.keymap.set

-- Guardado rápido.
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Guardar archivo" })

-- Splits.
map("n", "<leader>|", "<C-w>v", { desc = "Split vertical", remap = true })
map("n", "<leader>-", "<C-w>s", { desc = "Split horizontal", remap = true })

-- Navegación entre paneles.
map("n", "<C-h>", "<C-w>h", { desc = "Ir al panel izquierdo", remap = true })
map("n", "<C-j>", "<C-w>j", { desc = "Ir al panel inferior", remap = true })
map("n", "<C-k>", "<C-w>k", { desc = "Ir al panel superior", remap = true })
map("n", "<C-l>", "<C-w>l", { desc = "Ir al panel derecho", remap = true })

-- Redimensionado.
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Aumentar altura del panel" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Reducir altura del panel" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Reducir anchura del panel" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Aumentar anchura del panel" })
map("n", "<leader>w=", "<cmd>wincmd =<cr>", { desc = "Igualar tamaño de paneles" })

-- Terminal flotante en la raíz del proyecto.
local function float_terminal(cwd)
  Snacks.terminal.toggle(nil, {
    cwd = cwd,
    env = { NVIM_FLOAT_TERMINAL = "1" },
    win = { position = "float" },
  })
end

map("n", "<leader>ft", function()
  float_terminal(LazyVim.root())
end, { desc = "Terminal flotante (raíz)" })

map("n", "<leader>fT", function()
  float_terminal(vim.uv.cwd())
end, { desc = "Terminal flotante (cwd)" })

-- Lazygit. Se usa la integración nativa de Snacks/LazyVim.
map("n", "<leader>gg", function()
  if vim.fn.executable("lazygit") == 0 then
    vim.notify("lazygit no está instalado en el PATH.", vim.log.levels.WARN, { title = "DevOps" })
    return
  end
  Snacks.lazygit({ cwd = LazyVim.root.git() })
end, { desc = "Lazygit (raíz)" })

map("n", "<leader>gG", function()
  if vim.fn.executable("lazygit") == 0 then
    vim.notify("lazygit no está instalado en el PATH.", vim.log.levels.WARN, { title = "DevOps" })
    return
  end
  Snacks.lazygit({ cwd = vim.uv.cwd() })
end, { desc = "Lazygit (cwd)" })

-- Lazydocker en terminal flotante.
map("n", "<leader>ld", function()
  if vim.fn.executable("lazydocker") == 0 then
    vim.notify(
      "lazydocker no está instalado. Instálalo y vuelve a abrir Neovim.",
      vim.log.levels.WARN,
      { title = "DevOps" }
    )
    return
  end
  Snacks.terminal.toggle({ "lazydocker" }, {
    env = { NVIM_LAZYDOCKER = "1" },
    win = { position = "float" },
  })
end, { desc = "Lazydocker flotante" })
