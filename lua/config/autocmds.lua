-- Autocmds propios.

-- Guardado automático opcional: NVIM_AUTOSAVE=1.
-- No guarda buffers especiales, sin nombre o no modificados.
if vim.env.NVIM_AUTOSAVE == "1" then
  vim.api.nvim_create_autocmd({ "FocusLost", "BufLeave", "InsertLeave" }, {
    group = vim.api.nvim_create_augroup("UserAutoSave", { clear = true }),
    callback = function()
      local file = vim.api.nvim_buf_get_name(0)
      if vim.bo.modified and vim.bo.buftype == "" and file ~= "" and vim.fn.filereadable(file) == 1 then
        vim.cmd("silent! write")
      end
    end,
  })
end
