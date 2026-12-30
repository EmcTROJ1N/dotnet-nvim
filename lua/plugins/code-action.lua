-- Rider-style quick fixes: Alt+Enter opens code actions with a diff preview,
-- a lightbulb in the sign column shows when actions are available.
return {
  {
    "rachartier/tiny-code-action.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
    },
    event = "LspAttach",
    opts = {
      backend = "vim", -- "delta" is prettier but slow on large actions
      picker = "telescope",
    },
    config = function(_, opts)
      require("tiny-code-action").setup(opts)

      -- Workaround for a plugin bug that breaks OmniSharp.
      -- OmniSharp sends actions without edits and registers codeAction/resolve per
      -- document (dynamic registration). The plugin calls client:supports_method()
      -- without a bufnr, so Neovim checks the *current* buffer, which is the Telescope
      -- prompt, gets false, skips resolve and applies an empty action: nothing happens.
      local lsp_actions = require("tiny-code-action.action")
      local orig_support_resolve = lsp_actions.support_resolve
      lsp_actions.support_resolve = function(client, bufnr)
        if client and bufnr and client:supports_method("codeAction/resolve", bufnr) then
          return true
        end
        return orig_support_resolve(client, bufnr)
      end

      -- apply_action has its own bufnr-less check; route it through the fixed one,
      -- and ignore a preview-cached action that came back without an edit or command.
      local telescope_picker = require("tiny-code-action.pickers.telescope")
      telescope_picker.apply_action = function(action, client, context, bufnr, resolved)
        if resolved and (resolved.edit or resolved.command) then
          lsp_actions.apply(resolved, client, context, bufnr)
        else
          lsp_actions.apply_with_resolve(action, client, context, bufnr)
        end
      end

      local function code_action()
        require("tiny-code-action").code_action()
      end
      vim.keymap.set({ "n", "x", "i" }, "<M-CR>", code_action, { desc = "Code actions (quick fix)" })
      vim.keymap.set({ "n", "x" }, "<leader>ca", code_action, { desc = "Code actions (quick fix)" })
    end,
  },
  {
    "kosayoda/nvim-lightbulb",
    event = "LspAttach",
    opts = {
      sign = { enabled = true, text = "💡" },
      autocmd = {
        enabled = true,
        updatetime = -1, -- keep vim.opt.updatetime from core/options.lua
      },
    },
  },
}
