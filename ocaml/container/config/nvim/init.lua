-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " "

-- Options
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.tabstop = 2 -- OCaml convention: 2-space indent
vim.opt.shiftwidth = 2
vim.opt.smartindent = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.clipboard = "unnamedplus"
vim.opt.undofile = true
vim.opt.scrolloff = 8
vim.opt.updatetime = 250
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- 標準のライトテーマは背景が薄いグレーなので、編集領域だけ白にする。
vim.opt.background = "light"
vim.cmd.colorscheme("default")
vim.cmd("highlight Normal guibg=#ffffff")

-- 補完候補の表示中もカーソルを動かせるよう、矢印キーの補完用マッピングは経由しない。
vim.keymap.set("i", "<C-f>", "<Right>")
vim.keymap.set("i", "<C-b>", "<Left>")
vim.keymap.set("i", "<C-n>", "<Down>")
vim.keymap.set("i", "<C-p>", "<Up>")

-- Plugins
require("lazy").setup({
  {
    "neovim/nvim-lspconfig",
    dependencies = { "hrsh7th/cmp-nvim-lsp" },
    config = function()
      -- Nvim 0.11+ native API. nvim-lspconfig still ships the ocamllsp defaults
      -- (filetypes, root markers); we extend them with cmp capabilities here.
      local capabilities = require("cmp_nvim_lsp").default_capabilities()
      vim.lsp.config("ocamllsp", {
        capabilities = capabilities,
      })
      vim.lsp.enable("ocamllsp")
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
    -- Pin to master: the rewritten `main` branch drops the classic
    -- `nvim-treesitter.configs` API and the `:TSInstallSync` command.
    branch = "master",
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
vim.keymap.set("n", "<leader>cc", "<cmd>!mlb %:p:h:S<CR>",
  { desc = "Compile" })
vim.keymap.set("n", "<leader>cr", "<cmd>terminal cd %:p:h:S && dune exec ./main.exe<CR>",
  { desc = "Run" })
vim.keymap.set("n", "<leader>ct", "<cmd>!ojt %:p:h:S<CR>",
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
    vim.keymap.set("n", "<leader>cf", function() vim.lsp.buf.format() end, opts)
    vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
    vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)
  end,
})
