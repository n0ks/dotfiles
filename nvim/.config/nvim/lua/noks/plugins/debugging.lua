-- Breakpoint on the cursor line, if any (used to prefill condition / log message prompts).
local function get_breakpoint_by_line()
  local line = vim.api.nvim_win_get_cursor(0)[1]
  local buf = vim.api.nvim_get_current_buf()
  local bps = require("dap.breakpoints").get(buf)
  return vim.iter(bps[buf] or {}):find(function(bp)
    return bp.line == line
  end)
end

return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "leoluz/nvim-dap-go",
      -- Listed as a dependency so it is loaded (and its nvim-dap listeners registered)
      -- whenever nvim-dap loads, whatever triggered it (keys, flutter-tools, neotest...).
      {
        "igorlfs/nvim-dap-view",
        version = "1.*",
        main = "dap-view",
        opts = {
          winbar = {
            sections = { "watches", "scopes", "exceptions", "breakpoints", "threads", "repl", "console" },

            default_section = "repl",
            controls = { enabled = true },
          },
          virtual_text = { enabled = true },
          -- Open on launch/attach, never close automatically: keeps the console tab
          -- (and the output of a crashed session) visible until <F7>.
          auto_toggle = "open",
        },
      },
    },
    keys = {
      {
        "<F5>",
        function()
          require("dap").continue()
        end,
        desc = "Debug: Start/Continue",
      },
      -- F1-F4 are Flutter run/reload/restart/commands on dart buffers.
      {
        "<F8>",
        function()
          require("dap").step_into()
        end,
        desc = "Debug: Step Into",
      },
      {
        "<F9>",
        function()
          require("dap").step_over()
        end,
        desc = "Debug: Step Over",
      },
      {
        "<F10>",
        function()
          require("dap").step_out()
        end,
        desc = "Debug: Step Out",
      },
      {
        "<leader>db",
        function()
          require("dap").toggle_breakpoint()
        end,
        desc = "Debug: Toggle Breakpoint",
      },
      {
        "<leader>B",
        function()
          local bp = get_breakpoint_by_line()
          vim.ui.input({
            prompt = "Breakpoint condition: ",
            default = bp and bp.condition,
            completion = "customlist,v:lua.require'dap-view'.complete",
          }, function(input)
            if input then
              require("dap").set_breakpoint(input, bp and bp.hitCondition, bp and bp.logMessage)
            end
          end)
        end,
        desc = "Debug: Set Conditional Breakpoint",
      },
      {
        "<leader>dp",
        function()
          local bp = get_breakpoint_by_line()
          vim.ui.input({
            prompt = "Log point message (exprs in {}): ",
            default = bp and bp.logMessage,
            completion = "customlist,v:lua.require'dap-view'.complete",
          }, function(input)
            if input then
              require("dap").set_breakpoint(bp and bp.condition, bp and bp.hitCondition, input)
            end
          end)
        end,
        desc = "Debug: Set Log Point",
      },
      -- Toggle to see last session result. Without this, you can't see session output in case of unhandled exception.
      {
        "<F7>",
        function()
          require("dap-view").toggle()
        end,
        desc = "Debug: Toggle View",
      },
      {
        "<M-\\>",
        function()
          require("dap-view").toggle()
        end,
        desc = "Debug: Toggle View",
      },
      {
        "<M-i>",
        function()
          require("dap-view").hover()
        end,
        mode = { "n", "x" },
        desc = "Debug: Hover / Eval",
      },
      {
        "<leader>dw",
        function()
          require("dap-view").add_expr()
        end,
        mode = { "n", "x" },
        desc = "Debug: Add Watch",
      },
      {
        "<leader>d?",
        function()
          require("dap-view").jump_to_view("scopes")
        end,
        desc = "Debug: Scopes",
      },
      {
        "<leader>dr",
        function()
          require("dap-view").jump_to_view("repl")
        end,
        desc = "Debug: REPL",
      },
    },
    config = function()
      local dap = require("dap")
      local utils = require("dap.utils")

      require("dap-go").setup()

      local js_based_languages = {
        "typescript",
        "javascript",
        "typescriptreact",
        "javascriptreact",
      }
      -- One js-debug server backs every pwa-* session type. The package is
      -- guaranteed by mason-tool-installer (see plugins/mason-tools.lua).
      local js_debug_server = vim.fn.stdpath("data")
        .. "/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js"

      local function js_debug_adapter()
        return {
          type = "server",
          port = "${port}",
          host = "localhost",
          executable = {
            command = "node",
            args = { js_debug_server, "${port}" },
          },
        }
      end

      dap.adapters["pwa-node"] = js_debug_adapter()
      dap.adapters["pwa-chrome"] = js_debug_adapter()

      local vscode = require("dap.ext.vscode")

      vscode.type_to_filetypes["node"] = js_based_languages
      vscode.type_to_filetypes["pwa-node"] = js_based_languages

      for _, language in pairs(js_based_languages) do
        dap.configurations[language] = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Launch file",
            program = "${file}",
            cwd = "${workspaceFolder}",
            sourceMaps = true,
            -- protocol = "inspector",
            -- skipFiles = { "<node_internals>/**", "node_modules/**" },
            -- resolveSourceMapLocations = {
            --   "${workspaceFolder}/**",
            --   "!**/node_modules/**",
            -- },
          },
          {
            type = "pwa-node",
            request = "attach",
            port = 9231,
            name = "Attach to process ID",
            processId = utils.pick_process,
            cwd = "${workspaceFolder}",
          },
          {
            type = "pwa-chrome",
            request = "launch",
            name = "Launch & Debug Chrome",
            url = function()
              -- nvim-dap runs this as a coroutine and passes the session
              -- thread as the first argument. Resuming coroutine.running()
              -- from the caller wakes the wrong thread.
              return coroutine.create(function(dap_run_co)
                vim.ui.input({
                  prompt = "Enter URL: ",
                  default = "http://localhost:3000",
                }, function(url)
                  coroutine.resume(dap_run_co, url)
                end)
              end)
            end,
            webRoot = vim.fn.getcwd(),
            protocol = "inspector",
            sourceMaps = true,
            userDataDir = false,
          },
          {
            name = "----- ↓ launch.json configs ↓ -----",
            type = "",
            request = "launch",
          },
        }
      end

      -- DAP highlight groups
      -- vim.api.nvim_set_hl(0, "DapBreakpointColor", { fg = "#3d59a1" })
      -- vim.api.nvim_set_hl(0, "DapStoppedColor", { fg = "#9ece6a" })
      -- vim.api.nvim_set_hl(0, "DapLogPointColor", { fg = "#FFFF00" })
      -- vim.api.nvim_set_hl(0, "DapRejectedColor", { fg = "#f09000" })
      -- vim.api.nvim_set_hl(0, "DapStoppedLine", { default = true, link = "Visual" })

      -- DAP signs
      -- local signs = {
      --   { name = "DapBreakpoint", text = "●", texthl = "DapBreakpointColor" },
      --   { name = "DapStopped", text = "▶", texthl = "DapStoppedColor", linehl = "DapStoppedLine" },
      --   { name = "DapBreakpointCondition", text = "◆", texthl = "DapBreakpointColor" },
      --   { name = "DapBreakpointRejected", text = "●", texthl = "DapRejectedColor" },
      --   { name = "DapLogPoint", text = "◆", texthl = "DapLogPointColor" },
      -- }
      -- for _, sign in ipairs(signs) do
      --   vim.fn.sign_define(sign.name, {
      --     text = sign.text,
      --     texthl = sign.texthl,
      --     linehl = sign.linehl or "",
      --     numhl = "",
      --   })
      -- end

      dap.defaults.fallback.exception_breakpoints = { "raised" }

      -- Enable autocompletion in DAP REPL
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "dap-repl",
        callback = function()
          require("dap.ext.autocompl").attach()
        end,
      })
    end,
  },
}
