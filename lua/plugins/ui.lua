return {
  {
    "nvim-mini/mini.icons",
    opts = function(_, opts)
      -- Fallback ASCII cuando la terminal remota no tiene una Nerd Font.
      opts.style = vim.g.have_nerd_font and "glyph" or "ascii"
      return opts
    end,
  },
}
