return {
  "olimorris/codecompanion.nvim",
  version = "^19.0.0",
  lazy = true,
  cmd = {
    "CodeCompanion",
    "CodeCompanionActions",
    "CodeCompanionChat",
  },
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-treesitter/nvim-treesitter",
  },
  keys = {
    { "<leader>ic", "<cmd>CodeCompanionChat Toggle<cr>", desc = "IA: abrir/cerrar chat" },
    { "<leader>ia", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "IA: acciones" },
    { "<leader>is", "<cmd>CodeCompanionChat Add<cr>", mode = "v", desc = "IA: añadir selección al chat" },
    { "<leader>ii", "<cmd>CodeCompanion<cr>", mode = { "n", "v" }, desc = "IA: edición inline" },
  },
  opts = function()
    local provider = (vim.env.NVIM_AI_PROVIDER or "openrouter"):lower()
    local supported = {
      openrouter = true,
      anthropic = true,
      openai = true,
      ollama = true,
    }

    if not supported[provider] then
      vim.notify(
        ("NVIM_AI_PROVIDER=%s no es válido; usando openrouter."):format(provider),
        vim.log.levels.WARN,
        { title = "CodeCompanion" }
      )
      provider = "openrouter"
    end

    local model = vim.trim(vim.env.NVIM_AI_MODEL or "")
    local adapter = model ~= "" and { name = provider, model = model } or provider

    return {
      interactions = {
        chat = { adapter = adapter },
        inline = { adapter = adapter },
      },
    }
  end,
}
