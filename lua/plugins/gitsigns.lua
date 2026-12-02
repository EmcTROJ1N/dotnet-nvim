return {
  "lewis6991/gitsigns.nvim",
  config = function()
    require("gitsigns").setup({
      signs = {
        add    = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
      },
      current_line_blame = true,
      current_line_blame_opts = {
        virt_text = true,
        virt_text_pos = "eol",
        delay = 600,
        ignore_whitespace = true,
      },
      current_line_blame_formatter = " <author>, <author_time:%d %b %Y> · <summary>",
    })

  end,
}
