-- Neovimの起動場所にかかわらず、開いている解答のDuneプロジェクトを使う。
return {
  indent = 2,
  server = "ocamllsp",
  compile = "<cmd>!mlb %:p:h:S<CR>",
  run = "<cmd>terminal cd %:p:h:S && dune exec ./main.exe<CR>",
  test = "<cmd>!ojt %:p:h:S<CR>",
}
