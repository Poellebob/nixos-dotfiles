{
  programs.nixvim.plugins.lsp.servers.ltex = {
    enable = true;
    settings = {
      loadLangs = [ "en-US" ];
    };
  };
}
