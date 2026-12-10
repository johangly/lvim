-- Opciones cargadas después de los defaults de LazyVim.

local nerd_font = (vim.env.NVIM_NERD_FONT or "1"):lower()
vim.g.have_nerd_font = nerd_font ~= "0" and nerd_font ~= "false"
vim.g.transparent_background = vim.env.NVIM_TRANSPARENT == "1"
vim.g.lazyvim_lite = require("config.lite").enabled

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.numberwidth = 4
vim.opt.termguicolors = true

-- Portapapeles:
--   * Local: usa el proveedor del sistema si existe.
--   * SSH o terminal sin proveedor: OSC 52, que copia al portapapeles del cliente.
local ssh = (vim.env.SSH_CONNECTION or "") ~= "" or (vim.env.SSH_TTY or "") ~= ""
local has_system_clipboard = vim.fn.executable("wl-copy") == 1
  or vim.fn.executable("xclip") == 1
  or vim.fn.executable("xsel") == 1
  or vim.fn.executable("pbcopy") == 1

local ok, osc52 = pcall(require, "vim.ui.clipboard.osc52")
if ok and (ssh or not has_system_clipboard) then
  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = osc52.copy("+"),
      ["*"] = osc52.copy("*"),
    },
    paste = {
      ["+"] = osc52.paste("+"),
      ["*"] = osc52.paste("*"),
    },
  }
end

vim.opt.clipboard = "unnamedplus"
