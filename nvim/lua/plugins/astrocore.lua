-- AstroCore provides a central place to modify mappings, vim options, autocommands, and more!
-- Configuration documentation can be found with `:h astrocore`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    -- Configure core features of AstroNvim
    features = {
      large_buf = { size = 1024 * 256, lines = 10000 }, -- set global limits for large files for disabling features like treesitter
      autopairs = true, -- enable autopairs at start
      cmp = true, -- enable completion at start
      diagnostics = { virtual_text = true, virtual_lines = false }, -- diagnostic settings on startup
      highlighturl = true, -- highlight URLs at start
      notifications = true, -- enable notifications at start
    },
    -- Diagnostics configuration (for vim.diagnostics.config({...})) when diagnostics are on
    diagnostics = {
      virtual_text = true,
      underline = true,
    },
    -- passed to `vim.filetype.add`
    filetypes = {
      -- see `:h vim.filetype.add` for usage
      extension = {
        foo = "fooscript",
      },
      filename = {
        [".foorc"] = "fooscript",
      },
      pattern = {
        [".*/etc/foo/.*"] = "fooscript",
      },
    },
    -- vim options can be configured here
    options = {
      opt = { -- vim.opt.<key>
        relativenumber = true, -- sets vim.opt.relativenumber
        number = true, -- sets vim.opt.number
        spell = false, -- sets vim.opt.spell
        signcolumn = "yes", -- sets vim.opt.signcolumn to yes
        wrap = false, -- sets vim.opt.wrap
      },
      g = { -- vim.g.<key>
        -- configure global vim variables (vim.g)
        -- NOTE: `mapleader` and `maplocalleader` must be set in the AstroNvim opts or before `lazy.setup`
        -- This can be found in the `lua/lazy_setup.lua` file
      },
    },
    -- Mappings can be configured through AstroCore as well.
    -- NOTE: keycodes follow the casing in the vimdocs. For example, `<Leader>` must be capitalized
    mappings = {
      -- first key is the mode
      n = {
        -- second key is the lefthand side of the map

        -- navigate buffer tabs
        ["]b"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
        ["[b"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },

        -- mappings seen under group name "Buffer"
        ["<Leader>bd"] = {
          function()
            require("astroui.status.heirline").buffer_picker(
              function(bufnr) require("astrocore.buffer").close(bufnr) end
            )
          end,
          desc = "Close buffer from tabline",
        },
        ["<Leader>cs"] = {
          function()
            -- 1. 弹出干净无预填的输入框
            vim.ui.input({
              prompt = "🔍 Cscope 查找符号 (留空回车查找当前单词): ",
              default = "", -- 保持完全空白
            }, function(input)
              -- 如果按 Esc 取消，则直接退出
              if not input then return end
              
              -- 去除输入内容前后的空格
              input = vim.trim(input)
              
              -- 2. 核心逻辑判断
              if input ~= "" then
                -- 如果用户输入了内容，查找用户输入的内容
                vim.cmd("Cscope find s " .. input)
              else
                -- 如果输入为空（直接敲了回车），则自动抓取光标下的单词进行查找
                local cword = vim.fn.expand("<cword>")
                if cword ~= "" then
                  vim.cmd("Cscope find s " .. cword)
                else
                  vim.notify("光标下没有有效的单词且未输入任何内容", vim.log.levels.WARN)
                end
              end
            end)
          end,
          desc = "交互式查找符号(Symbol)",
        },
        ["<Leader>cg"] = {
          function()
            vim.cmd("Cscope find g " .. vim.fn.expand("<cword>"))
          end,
          desc = "查找全局定义(Definition)",
        },
        ["<Leader>cc"] = {
          function()
            vim.cmd("Cscope find c " .. vim.fn.expand("<cword>"))
          end,
          desc = "查找调用此函数的函数(Calls)",
        },
        ["<Leader>ct"] = {
          function()
            vim.cmd("Cscope find t " .. vim.fn.expand("<cword>"))
          end,
          desc = "查找该文本字符串(Text)",
        },
        ["<Leader>cf"] = {
          function()
            vim.cmd("Cscope find f " .. vim.fn.expand("<cword>"))
          end,
          desc = "查找该文件名(File)",
        },

        -- tables with just a `desc` key will be registered with which-key if it's installed
        -- this is useful for naming menus
        -- ["<Leader>b"] = { desc = "Buffers" },

        -- setting a mapping to false will disable it
        -- ["<C-S>"] = false,
      },
    },
  },
}
