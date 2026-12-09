return {
  {
    "akinsho/flutter-tools.nvim",
    ft = "dart",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "stevearc/dressing.nvim",
    },
    config = function()
      -- Defined once here, not in on_attach: dartls attach was redefining
      -- these global commands on every buffer.
      -- custom_lint boots its own analysis server, so it is explicit
      -- and async -- never wired to BufWritePost.
      vim.cmd([[
        command! BuildRunner AsyncRun -mode=term -focus=0 -rows=12 dart run build_runner build --delete-conflicting-outputs
        command! L10n AsyncRun -mode=term -focus=0 -rows=12 flutter gen-l10n
        command! DartFix AsyncRun -cwd=$(VIM_FILEDIR) dart fix --apply
        command! Golden AsyncRun -cwd=$(VIM_CWD) flutter test --update-goldens
        command! ToFreezed AsyncRun! -cwd=$(VIM_FILEDIR) quicktype "$(VIM_FILEPATH)" -l dart --no-enums --use-freezed -o "$(VIM_FILEPATH)"
        command! CustomLint AsyncRun -mode=term -focus=0 -rows=12 -cwd=$(VIM_ROOT) dart run custom_lint
      ]])

      require("flutter-tools").setup({
        closing_tags = {
          enabled = true,
        },
        widget_guides = {
          enabled = false,
        },
        fvm = true,
        debugger = {
          enabled = true,
          run_via_dap = true,
          register_configurations = function(_)
            -- require("dap").configurations.dart = {}
            require("dap.ext.vscode").load_launchjs()
          end,
        },
        dev_log = {
          enabled = false,
          open_cmd = "tabedit",
          notify_errors = false,
          filter = function(log)
            if string.find(log, "flutter") then
              return log
            end
            return nil
          end,
        },
        dev_tools = {
          autostart = true,
        },
        lsp = {
          -- flutter-tools builds its own capabilities and merges whatever it
          -- is handed; without this, dartls is the one client that misses
          -- blink's.
          capabilities = require("blink.cmp").get_lsp_capabilities(),
          settings = {
            showTodos = false,
            renameFilesWithClasses = "always",
            documentation = "full",
            lineLength = 120,
            inlayHints = false,
          },
          color = {
            enabled = true,
            virtual_text = false,
          },
          on_attach = function(_, bufnr)
            local map = require("noks.configs.utils").map

            vim.o.textwidth = 120

            vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })

            map("n", "<F1>", ":FlutterRun<CR>", { buffer = bufnr })
            map("n", "<F2>", ":FlutterReload<CR>", { buffer = bufnr })
            map("n", "<F3>", ":FlutterRestart<CR>", { buffer = bufnr })
            map("n", "<F4>", ":lua require('telescope').extensions.flutter.commands()<CR>", { buffer = bufnr })
            -- Overrides the global <F5> (plugins/debugging.lua) on dart buffers: with no debug
            -- session, pick a device and run on it; during a session, plain dap.continue().
            map("n", "<F5>", function()
              local dap = require("dap")
              if dap.session() then
                dap.continue()
              else
                vim.cmd("FlutterDevices")
              end
            end, { buffer = bufnr, desc = "Flutter: Select device & run / Debug: Continue" })
          end,
        },
      })

      -- flutter-tools ships the telescope extension; nothing registers it otherwise.
      pcall(require("telescope").load_extension, "flutter")
    end,
  },
}
