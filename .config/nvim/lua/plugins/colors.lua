return {
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,
    opts = {
      transparent_mode = true,
    },
  },

  -- Set the LazyVim colorscheme
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "gruvbox",
    },
  },

  -- Extra transparency fixes for anything the theme doesn't clear
  {
    "LazyVim/LazyVim",
    init = function()
      vim.cmd([[
        hi Normal guibg=none
        hi NormalNC guibg=none
        hi SignColumn guibg=none
        hi LineNr guibg=none
        hi EndOfBuffer guibg=none
        hi NormalFloat guibg=none
        hi FloatBorder guibg=none
      ]])
    end,
  },
}
