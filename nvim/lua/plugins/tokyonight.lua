return {
  "folke/tokyonight.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    lualine_bold = true,
    style = "night",
    styles = {
      comments = { italic = true },
      keywords = { italic = true, bold = true },
      functions = { bold = true },
      variables = { bold = true },
    },
  },
}
