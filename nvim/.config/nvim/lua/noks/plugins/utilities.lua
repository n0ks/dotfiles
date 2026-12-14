return {
  { "nvim-tree/nvim-web-devicons", lazy = true },
  { "tpope/vim-repeat", event = "VeryLazy" },
  { "johmsalas/text-case.nvim", config = true, event = "VeryLazy" },
  { "mzlogin/vim-markdown-toc", event = "BufEnter *.md" },
  { "skywind3000/asyncrun.vim", event = "VeryLazy" },
  { "tpope/vim-projectionist", cmd = { "A", "AV", "AS", "AT" } },
  { "junegunn/fzf", lazy = true, build = "./install --bin" },
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    build = "cd app && yarn install",
    init = function()
      vim.g.mkdp_filetypes = { "markdown" }
    end,
    ft = { "markdown" },
  },
  {
    "kevinhwang91/nvim-bqf",
    opts = {
      filter = {
        fzf = {
          extra_opts = { "--bind", "ctrl-o:toggle-all", "--delimiter", "│" },
        },
      },
      preview = {
        auto_preview = false,
      },
    },
    event = "VeryLazy",
  },
  -- No Comment.nvim: Neovim's built-in `gc`/`gcc` covers it. Comment.nvim (unmaintained since
  -- 2024) fails with "[Comment.nvim] nil" on 0.12, where vim.treesitter.get_parser() returns nil
  -- for a buffer without a parser instead of throwing.
}
