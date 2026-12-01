{
  programs.nvimx = {
    enable = true;
    vimAlias = true;
    defaultEditor = true;
    configDir = ./nvim;
    lockDir = ./nvim/nvimx-lock;
    treesitter.grammars = [
      "rust"
      "vue"
      "typescript"
      "javascript"
      "css"
    ];
    lock = {
      installCommand = true;
      projectDir = "/home/myuron/ghq/github.com/myuron/dotfiles/home-manager/nvimx";
      configDirRelative = "./nvim";
      lockDirRelative = "./nvim/nvimx-lock";
    };
  };
}
