return {
  {
    "nickkadutskyi/jb.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      transparent = false,
      disable_hl_args = {
        bold = false,
        italic = false,
      },
    },
    config = function(_, opts)
      require("jb").setup(opts)
      vim.opt.background = "dark"
      vim.cmd.colorscheme("jb")
    end,
  },
}
