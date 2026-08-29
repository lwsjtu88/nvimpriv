-- 文件路径: lua/plugins/cscope.lua
return {
  "dhananjaylatkar/cscope_maps.nvim",
  lazy = false,
  opts = {
    disable_maps = true, -- 禁用插件自带的默认快捷键，改由 AstroCore 统一接管
    skip_input_conversion = true,
    picker = "quickfix", -- 指定使用 quickfix 窗口展示结果
  },
  init = function()
    local qf_group = vim.api.nvim_create_augroup("CscopeQuickfixCustom", { clear = true })
    -- 1. 核心功能一：强制修改并锁定 Quickfix 窗口大小
    vim.api.nvim_create_autocmd("BufWinEnter", {
      group = qf_group,
      pattern = "*",
      callback = function()
        if vim.bo.buftype == "quickfix" then
          vim.cmd("resize 20")      -- 设置高度为 20 行
          vim.wo.winfixheight = true -- 锁定高度防止被挤压
        end
      end,
    })

    -- 2. 核心功能二：选中结果并按下 Enter 之后自动关闭 Quickfix
    vim.api.nvim_create_autocmd("FileType", {
      group = qf_group,
      pattern = "qf", -- 仅针对 Quickfix 类型的缓冲区生效
      callback = function(args)
        -- 为当前 Quickfix 缓冲区局映射 Enter 键
        vim.keymap.set("n", "<CR>", function()
          -- 获取当前光标所在的行号（即选中的结果行）
          local line = vim.fn.line(".")
          
          -- 1. 先关闭当前的 Quickfix 窗口
          vim.cmd("cclose")
          
          -- 2. 跳转到刚才选中的那一行
          -- cc 命令可以带行号，例如 :2cc 会直接跳转到 quickfix 列表的第2条记录
          local success, err = pcall(vim.cmd, line .. "cc")
          if not success then
            -- 如果跳转失败（例如在空行回车），重新打开 quickfix 避免卡死
            vim.cmd("copen")
          end
        end, { buffer = args.buf, silent = true, desc = "跳转并关闭 Quickfix" })
      end,
    })
  end,
}

