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
          -- flutter-tools only offers what is in dap.configurations.dart (it resets that list to
          -- its own defaults right before calling this). nvim-dap's built-in launch.json provider
          -- only feeds dap.continue(), so the launch.json entries still have to be appended here
          -- for :FlutterRun to see them. getconfigs() replaces the deprecated load_launchjs().
          register_configurations = function(_)
            local dap = require("dap")
            local ok, launchjs = pcall(require("dap.ext.vscode").getconfigs)
            if not ok then
              vim.notify(("flutter-tools: can't read launch.json: %s"):format(launchjs), vim.log.levels.WARN)
              return
            end
            local configs = dap.configurations.dart or {}
            for _, c in ipairs(launchjs) do
              if c.type == "dart" then
                configs = vim.tbl_filter(function(existing)
                  return existing.name ~= c.name
                end, configs)
                table.insert(configs, c)
              end
            end
            dap.configurations.dart = configs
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
          -- No `color` block: plugin-managed document colors are deprecated on Neovim 0.12+,
          -- where vim.lsp.document_color is on by default (style "background").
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
