-- サブディレクトリの解答も操作できるよう、シェルには編集中のファイルの絶対パスを渡す。
return {
  indent = 4,
  server = "clangd",
  options = { cmd = { "clangd", "--background-index", "--clang-tidy" } },
  compile = "<cmd>!cxx %:p:S<CR>",
  run = "<cmd>terminal %:p:r:S<CR>",
  test = "<cmd>!ojt %:p:S<CR>",
}
