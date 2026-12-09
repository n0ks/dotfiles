return {

  {
    "vague2k/vague.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("vague").setup({ transparent = true })
      vim.cmd("colorscheme vague")
    end,
  },

  -- Use `:colorscheme catppuccin-mocha`: nvim 0.12 ships a built-in `catppuccin` that shadows the plugin
  {
    "catppuccin/nvim",
    lazy = true,
    config = function()
      require("catppuccin").setup({
        term_colors = false,
        flavour = "mocha",
        transparent_background = true,
        show_end_of_buffer = false,
        float = {
          transparent = true,
          solid = true,
        },
        color_overrides = {
          all = {
            text = "#ffffff",
          },
          -- mocha = {
          -- 	base = "#000000",
          -- 	mantle = "#000000",
          -- 	crust = "#000000",
          -- },
        },
        integrations = {
          gitsigns = true,
          telescope = true,
          dap = {
            enabled = true,
            enable_ui = true,
          },
        },
      })
    end,
  },

  -- Lazy-loaded: lazy.nvim loads each one on `:colorscheme <name>`
  { "folke/tokyonight.nvim", lazy = true, opts = { style = "night", transparent = true } },
  { "rebelot/kanagawa.nvim", lazy = true, opts = { transparent = true } },
  { "rose-pine/neovim", name = "rose-pine", lazy = true, opts = { styles = { transparency = true } } },
  { "ellisonleao/gruvbox.nvim", lazy = true, opts = { transparent_mode = true } },
  {
    "sainnhe/gruvbox-material",
    lazy = true,
    init = function()
      vim.g.gruvbox_material_transparent_background = 1
    end,
  },
  {
    "sainnhe/everforest",
    lazy = true,
    init = function()
      vim.g.everforest_transparent_background = 1
    end,
  },
  { "EdenEast/nightfox.nvim", lazy = true, opts = { options = { transparent = true } } },
  { "navarasu/onedark.nvim", lazy = true, opts = { transparent = true } },
  { "Mofiqul/dracula.nvim", lazy = true, opts = { transparent_bg = true } },
  { "gbprod/nord.nvim", lazy = true, opts = { transparent = true } },
  { "scottmckendry/cyberdream.nvim", lazy = true, opts = { transparent = true } },
  { "Mofiqul/vscode.nvim", lazy = true, opts = { transparent = true } },
  { "projekt0n/github-nvim-theme", name = "github-theme", lazy = true, opts = { options = { transparent = true } } },
  { "craftzdog/solarized-osaka.nvim", lazy = true, opts = { transparent = true } },
}
