{
  # default vars
  # timezone and locale
  timeZone = "America/New_York";
  defaultLocale = "en_US.UTF-8";
  # default login shell (pkgs attribute name, e.g. "zsh", "fish", "nushell")
  defaultUserShell = "zsh";
  # purr injects home.username/homeDirectory for `<user>@<host>` homes.
  injectHomeUser = false;
  # Your name
  name = "nixos";
  # Your real name (currently used as git name)
  realName = "NixOS";
  # Your email
  email = {
    address = "nixos@example.com";
    # smtp.host = "smtp.example.com";
    # imap.host = "imap.example.com";
  };
  gpg = {
    # If you want git to use gpg, you can fill in the key id here
    signKey = "";
    encryptKey = "";
  };
  # Fill in the key that all your hosts trust.
  # Note that they have large permissions and need to be saved offline.
  authorizedKeys.keys = [ ];
  # starship config, see: https://starship.rs/config/
  starship.settings = builtins.fromTOML (builtins.readFile ./config/starship.toml);
}
