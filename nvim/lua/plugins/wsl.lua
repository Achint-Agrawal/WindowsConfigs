if vim.fn.has("wsl") ~= 1 then
  return {}
end

return {
  {
    "folke/sidekick.nvim",
    keys = {
      {
        "<leader>ac",
        function()
          require("config.copilot-tmux").send()
        end,
        desc = "Send File to Copilot (tmux)",
      },
      {
        "<leader>ac",
        function()
          require("config.copilot-tmux").send({ range = true })
        end,
        mode = "x",
        desc = "Send Selection to Copilot (tmux)",
      },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = { "bicep", "c", "c_sharp", "embedded_template", "sql" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        bicep = {},
        roslyn_ls = {},
        ruby_lsp = {
          reuse_client = function(client, config)
            config.cmd_cwd = config.root_dir
            return client.name == config.name and client.config.root_dir == config.root_dir
          end,
        },
        rubocop = { enabled = false },
      },
    },
  },
  {
    "mrcjkb/rustaceanvim",
    version = vim.fn.has("nvim-0.12") == 0 and "^8" or false,
  },
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft.ruby = nil
    end,
  },
}
