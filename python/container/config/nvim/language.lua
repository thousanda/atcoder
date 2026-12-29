-- 構文チェックで生成されるバイトコードは解答ディレクトリに残さない。
return {
  indent = 4,
  server = "pylsp",
  compile = "<cmd>!python3 -X pycache_prefix=/tmp/pycache -m py_compile %:p:S<CR>",
  run = "<cmd>terminal cd %:p:h:S && python3 -- %:t:S<CR>",
  test = "<cmd>!ojt %:p:S<CR>",
}
