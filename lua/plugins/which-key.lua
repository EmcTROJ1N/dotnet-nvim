return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  config = function()
    local wk = require("which-key")
    wk.setup({ preset = "modern", delay = 150 })
    wk.add({
      { "<leader>?",  desc = "Search all keymaps" },

      { "<leader>f",  group = "Find" },
      { "<leader>ff", desc = "Find files (Ctrl+T)" },
      { "<leader>fg", desc = "Search in files (Alt+F)" },
      { "<leader>fb", desc = "Open buffers" },


      { "<leader>g",  group = "Git" },
      { "<leader>gs", function() vim.cmd("Git") end,       desc = "Status / commit" },
      { "<leader>gd", function() vim.cmd("Git diff") end,  desc = "Diff" },
      { "<leader>gl", function() vim.cmd("Git log") end,   desc = "Log" },
      { "<leader>gb", function() vim.cmd("Branch") end,    desc = "Switch branch" },
      { "<leader>ga", function()
          for _, w in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(w)
            if vim.bo[buf].filetype == "gitsigns-blame" then
              vim.api.nvim_win_close(w, true)
              pcall(vim.api.nvim_buf_delete, buf, { force = true })
              return
            end
          end
          require("gitsigns").blame()
        end, desc = "Toggle blame" },
      { "<leader>gn", function()
          vim.ui.input({ prompt = "New branch name: " }, function(name)
            if name then vim.fn.system("git checkout -b " .. name); vim.notify("Created: " .. name) end
          end)
        end, desc = "New branch" },
      { "<leader>gp", function()
          local b = vim.fn.system("git branch --show-current"):gsub("\n", "")
          require("toggleterm.terminal").Terminal:new({ cmd = "git push origin " .. b, close_on_exit = false }):toggle()
        end, desc = "Push" },
      { "<leader>gu", function()
          require("toggleterm.terminal").Terminal:new({ cmd = "git pull", close_on_exit = false }):toggle()
        end, desc = "Pull" },

      { "<leader>r",  group = "Run" },
      { "<leader>rr", function() vim.cmd("Run") end,      desc = "Run project" },
      { "<leader>rs", function() vim.cmd("Stop") end,     desc = "Stop project" },
      { "<leader>rt", function() vim.cmd("Term") end,     desc = "Open terminal" },
      { "<leader>rp", function() vim.cmd("RunSetup") end, desc = "Pick startup project" },

      { "<leader>n",  group = "Navigate" },
      { "<leader>nd", vim.lsp.buf.definition,  desc = "Go to definition" },
      { "<leader>nr", vim.lsp.buf.references,  desc = "References" },
      { "<leader>nf", function()
          local client = vim.lsp.get_clients({ bufnr = 0 })[1]
          local enc    = client and client.offset_encoding or "utf-8"
          local params = vim.lsp.util.make_position_params(0, enc)
          vim.lsp.buf_request(0, "textDocument/definition", params, function(_, result)
            if not result or vim.tbl_isempty(result) then return end
            local def      = vim.islist(result) and result[1] or result
            local def_uri  = def.targetUri or def.uri
            local def_line = (def.targetSelectionRange or def.range).start.line
            local cur_uri  = vim.uri_from_bufnr(0)
            local cur_line = vim.api.nvim_win_get_cursor(0)[1] - 1
            if def_uri == cur_uri and def_line == cur_line then
              require("telescope.builtin").lsp_references({
                include_declaration = false,
                layout_strategy     = "bottom_pane",
                layout_config       = { height = 0.35 },
                previewer           = false,
              })
            else
              vim.lsp.util.jump_to_location(def, enc)
            end
          end)
        end, desc = "Smart: usages / definition" },

      { "<leader>l",   group = "LSP / Logs" },
      { "<leader>rn",  desc = "Rename symbol" },
      { "<leader>ca",  desc = "Code actions / quick fix (Alt+Enter)" },
      { "<leader>ll",  function() vim.cmd("Log") end,    desc = "Open debug log" },
      { "<leader>lL",  function() vim.cmd("LogLsp") end, desc = "Open LSP log" },
      { "<leader>lc",  function() vim.cmd("LogClear") end, desc = "Clear debug log" },

      { "<leader>t",  group = "Tools" },
      { "<leader>te", function() vim.cmd("Errors") end, desc = "Errors panel" },
      { "<leader>tt", function() vim.cmd("Todo") end,   desc = "TODO list" },


      { "<leader>m",  group = "EF Migrations" },
      { "<leader>mp", function() vim.cmd("EfSetup") end,  desc = "Pick projects" },
      { "<leader>mi", function() vim.cmd("EfStatus") end, desc = "Show EF config" },
      { "<leader>ma", function() vim.cmd("EfAdd") end,    desc = "Add migration" },
      { "<leader>mu", function() vim.cmd("EfUpdate") end, desc = "Update database" },
      { "<leader>ml", function() vim.cmd("EfList") end,   desc = "List migrations" },
      { "<leader>mr", function() vim.cmd("EfRemove") end, desc = "Remove last" },
      { "<leader>ms", function() vim.cmd("EfScript") end, desc = "Generate SQL script" },
    })
  end,
}
