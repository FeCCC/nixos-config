{
  config,
  pkgs,
  ...
}:
{
  users.users.root = {
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPsz1MFpoSAuJwToaEzRG32jzTxvt2cFYYsum0oGQi+A feccc"
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAuI1lhBy8o1saK1nczwcJKL0Y47u4i7HW5b09UQxYwdWo49lXhK40PLlWTD46srnHMC0bSTZcjoOxUGI2cT0xvawO8VlT/xDwcAvBO1STfertvKTDfAvLL4Q9QiqsG7HEpC/oxMV8+eQDnvHeidR80/96AC9ZSY2anuxPsMadINVAJbKtGWKk0c9YwYEsIlE2l5Ef7B8uVeu+/5tKwRbuteC+MIp7xvS1TEAejnKFuAjVIKV1gDaHPIhwifQcyj4gidemA6JH99iWLQA2v+dMdVNNxnvEp7FyvTdjFcT/NlRjGTDsaXn/BQBrrNdLemWDQ1knANja53aoJsFKClfYIQ2Fsw3RzbZwri46BDxcTYBFwxecYh/rP0Tdj0uRvDpGKS9LLhzSkXrp4Sjly9L6SihK3sF+DG7EpUvHt2dtvT8aexALswjTV4mr3czVsdBCijJeXbuXfXHtPnwKHKigzXEuzO9PVBivNqLyfTO/Bza1u3Xu9+h63mpsgdjjlEZIP/IIwkuFvlvOcfNX2R6pVVFah3bF2gzTATl9kjblXL0CagqL4/6X0YiA7dqoE7YeZDFNGy0RhtsqXmJ/npZnZvC7PyYm+G0iSMhQlRS9WXhucPsInaCooDQqUmAFhMNyVl6ocY8GbY/K7quqrBE4a1JBlIdgFBepFdh94FqgioYA8VmlBJqs5lbQyiJgaIMrrZaOv7bCJgbE4MbufltsjwFKgE4lCHXWTewW1QnDv2f57uPd1xktOSFh71moa4jgjN28QiYPke+9lC6sh5Jeza4UZeVGOzFKMY/TdNnuvDgCMdKgi0PEvZs0Q51Wv2j0P0QJPbV5m+ea0sNhZm1bG2TSpDffPLwAdx+i/Qnmy9iCIwWAl6nQCG8eOyuOlIhzFVLsAPRU3A2cBcIPnJJpXJ3C1RwNayl4SBSYpfngnHzz72rDlLGayFhBhwV9Ryzf90l+CBFU+0ylOijYzahZe5soMdsnMN/rpKcgRtfMk+GwcIxWGKkjCiHHsTyv2D3B5vP5nanF2k3kXAIamikU5liZtoGOnWQxfmFgeT3cDWqRZNLCxCRrlsDreukSVTcIyPZw+fd7CP+eoDSB+tKtc1yKuHf1YpDNGZ9TPrLPDR+lRMksNYYqik+A2Y9IdY+4u31xXzUNJCBwtSB8JbhfWlsVJy3obYqjRC4lqshgOWXw8jBLycms5ZeASXZ0gKpgWl72t79XAVmzuEZ07KtbscwV7D2J3EeGKg24M7xVoaLyP1TJxJQ0+bvfcZOBRPsAvqhB5n9Cj2itda9JdAZRxSL6mwZrU5Qy6CyI6RrkSCmxVUcTItM3lLbrv9SfwXvQB5iayhgwQPqAfCThRB8FZASJa9fmNmnKrbhk/gBPMQOS2Uj4R41Wvjvjq4HuN+pEajhsh1VbSdo0DSF+RxqMvtfNCBmX+Y+3VRMUNVL6DnULf7rcBBT1q6VFCYSGVKX5YSZkHKSqtvyyWy2sUXl8OONnMinslMR24qyuv4tbbfa/SZVJVCpav/2JpUo1nt4N6XPfLv9wFdwGioxRNw2ROdxC3udOWEb19ikAsv2HXB3KQwlWUcwZOSeXXxt1YeagZP7uVHgTSLLPj7chKpkyFj3y3fdg7LAqVB2Gpec22hi/OrsKoyyevcWmS8YoouiwxSjRGH+vuCc79M2g8sVSBZEoynrcv6AqkaSk7LzDN6GvTq2kEXu1gLurZSJ8LL6YmQ32bBfJCWdpQyYVU41hzLN2Qeytos0pL198K4R+20X7Dkrc4XxzKHhEQ/480TCA feccc"
    ];
    shell = pkgs.zsh;
  };

  sops.secrets.id_ed25519_default_pub = {
    path = "/root/.ssh/id_ed25519_default.pub";
  };
  sops.secrets.id_ed25519_default = {
    path = "/root/.ssh/id_ed25519_default";
  };
  sops.secrets.id_github_pub = {
    path = "/root/.ssh/id_github.pub";
  };
  sops.secrets.id_github = {
    path = "/root/.ssh/id_github";
  };
  sops.secrets.id_git_feccc_pub = {
    path = "/root/.ssh/id_git_feccc.pub";
  };
  sops.secrets.id_git_feccc = {
    path = "/root/.ssh/id_git_feccc";
  };
}
