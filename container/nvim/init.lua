-- プラグインはビルド中に検証済みのものだけを使う。起動時に取得し直さない。
vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/lazy/lazy.nvim")
local language = dofile(vim.fn.stdpath("config") .. "/language.lua")

vim.g.mapleader = " "

-- Options
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.tabstop = language.indent
vim.opt.shiftwidth = language.indent
vim.opt.smartindent = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.clipboard = "unnamedplus"
vim.opt.undofile = true
vim.opt.scrolloff = 8
vim.opt.updatetime = 250
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- カーソルの形はモードごとに保ち、色は端末でもテーマの Cursor に合わせる。
vim.opt.background = "light"
vim.cmd.colorscheme("catppuccin")
vim.opt.guicursor:append("a:Cursor")

-- 補完候補の表示中もカーソルを動かせるよう、矢印キーの補完用マッピングは経由しない。
vim.keymap.set("i", "<C-f>", "<Right>")
vim.keymap.set("i", "<C-b>", "<Left>")
vim.keymap.set("i", "<C-n>", "<Down>")
vim.keymap.set("i", "<C-p>", "<Up>")
vim.keymap.set("i", "<C-a>", "<Home>")
vim.keymap.set("i", "<C-e>", "<End>")
vim.keymap.set("i", "<C-d>", "<Del>")
-- 行末では改行だけを削除する。行内の削除でもレジスタは上書きしない。
vim.keymap.set("i", "<C-k>", function()
  return vim.fn.col(".") == vim.fn.col("$") and "<Del>" or '<C-o>"_D'
end, { expr = true })

-- Plugins
require("lazy").setup({
  {
    "neovim/nvim-lspconfig",
    dependencies = { "hrsh7th/cmp-nvim-lsp" },
    config = function()
      -- nvim-lspconfigの既定値に補完機能と各言語固有の設定を加える。
      vim.lsp.config(language.server, vim.tbl_extend("force", {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
      }, language.options or {}))
      vim.lsp.enable(language.server)
    end,
  },

  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")
      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          -- Ctrl+e は補完中も行末への移動に使う。
          ["<C-e>"] = cmp.config.disable,
          -- Ctrl+n/pは上下移動に使うため、補完候補の選択にはTabとShift+Tabを使う。
          ["<C-n>"] = cmp.config.disable,
          ["<C-p>"] = cmp.config.disable,
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
        }, {
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    config = function()
      require("nvim-treesitter.configs").setup({
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Grep" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
    },
  },

  { "windwp/nvim-autopairs", event = "InsertEnter", config = true },

  {
    "nvim-lualine/lualine.nvim",
    config = function()
      -- ステータスラインの色もエディタの配色に合わせる。
      require("lualine").setup({ options = { theme = "auto" } })
    end,
  },
}, {
  -- プロジェクトの.lazy.luaや不足した依存による未検証のコードの追加を防ぐ。
  local_spec = false,
  install = { missing = false },
  pkg = { enabled = false },
  rocks = { enabled = false },
})

-- Neovimの起動場所にかかわらず、編集中の解答と同じディレクトリにサンプルを取得する。
local function download_samples()
  local source = vim.api.nvim_buf_get_name(0)
  if source == "" or vim.bo.buftype ~= "" then
    vim.notify("先に解答ファイルを開いてください", vim.log.levels.WARN)
    return
  end

  vim.ui.input({ prompt = "AtCoderの問題URLを入力 > " }, function(input)
    local url = vim.trim(input or "")
    if url == "" then
      return
    end
    if not url:match("^https://atcoder%.jp/contests/[%w_%-]+/tasks/[%w_%-]+") then
      vim.notify("AtCoderの問題URLを確認してください", vim.log.levels.WARN)
      return
    end

    -- URLに含まれる記号をシェルに解釈させないように引数を分けて渡す。
    local dir = vim.fs.dirname(source)
    local result = vim.system({ "oj", "d", url }, { cwd = dir, text = true }):wait()
    if result.code ~= 0 then
      vim.notify(result.stderr .. result.stdout, vim.log.levels.ERROR)
      return
    end
    vim.notify("サンプルを保存しました " .. dir .. "/test/")
  end)
end

-- コンパイルとテストにはシェルと同じコマンドを使う。
vim.keymap.set("n", "<leader>cd", download_samples, { desc = "Download samples" })
vim.keymap.set("n", "<leader>cc", language.compile,
  { desc = "Compile" })
vim.keymap.set("n", "<leader>cr", language.run,
  { desc = "Run" })
vim.keymap.set("n", "<leader>ct", language.test,
  { desc = "Compile & test with oj" })

-- LSP keymaps (on attach)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local opts = { buffer = args.buf }
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method("textDocument/formatting") then
      vim.keymap.set("n", "<leader>cf", vim.lsp.buf.format, opts)
    end
    vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
    vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)
  end,
})
