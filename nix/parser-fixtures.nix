{
  pkgs,
  languages,
  treesitter,
}:
let
  inherit (pkgs) lib;
  registry = builtins.readFile (treesitter + "/lua/nvim-treesitter/parsers.lua");
  cachedGrammars = lib.listToAttrs (
    map (
      grammar: lib.nameValuePair grammar.language grammar
    ) pkgs.vimPlugins.nvim-treesitter.allGrammars
  );
  tagCommits = {
    "editorconfig/v2.0.0" = "c4d5e725e1bbf683b223f4bebe83142cefe68da5";
    "python/v0.25.0" = "293fdc02038ee2bf0e2e206711b69c90ac0d413f";
  };
  parserFixture =
    language:
    let
      entry = builtins.match ".*\n  ${language} = [{]\n    install_info = [{]([^}]*)[}].*" registry;
      installInfo =
        if entry == null then
          throw "No install_info for ${language} in the locked nvim-treesitter parser registry"
        else
          builtins.head entry;
      field =
        name:
        let
          match = builtins.match ".*\n      ${name} = '([^']+)',.*" installInfo;
        in
        if match == null then null else builtins.head match;
      revision = field "revision";
      rev =
        if revision != null && builtins.match "[0-9a-f]{40}" revision != null then
          revision
        else
          tagCommits."${language}/${toString revision}"
            or (throw "No pinned parser commit for ${language} (revision: ${toString revision})");
      cached = cachedGrammars.${language} or { };
    in
    if (cached.src.rev or null) == rev then
      cached
    else
      pkgs.tree-sitter.buildGrammar {
        inherit language;
        version = "0.0.0+rev=${builtins.substring 0 7 rev}";
        src = builtins.fetchGit {
          inherit rev;
          url = field "url";
          shallow = true;
        };
        location = field "location";
        generate = lib.hasInfix "\n      generate = true," installInfo;
      };
in
map parserFixture languages
