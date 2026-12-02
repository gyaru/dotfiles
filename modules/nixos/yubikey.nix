{
  services.pcscd.enable = true;

  security = {
    pam = {
      u2f.settings.cue = true;

      services.sudo.u2f = {
        enable = true;
        control = "sufficient";
      };
    };

    sudo.wheelNeedsPassword = true;
  };
}
