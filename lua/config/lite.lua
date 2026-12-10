local M = {}

local value = (vim.env.NVIM_LITE or ""):lower()
M.enabled = value == "1" or value == "true" or value == "yes"

return M
