{pkgs, ...}: {
  services.openssh = {
    enable = true;

    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
      KexAlgorithms = ["mlkem768x25519-sha256" "sntrup761x25519-sha512" "sntrup761x25519-sha512@openssh.com"];
      Ciphers = ["aes256-gcm@openssh.com" "chacha20-poly1305@openssh.com"];
      HostKeyAlgorithms = "ssh-mldsa44-ed25519";
      PubkeyAcceptedAlgorithms = "ssh-mldsa44-ed25519";
      Banner = "${pkgs.writeText "ssh-banner" ''

           |\---/|
           | ,_, |
            \_`_/-..----.
         ___/ `   ' ,""+ \
        (__...'   __\    |`.___.';
          (_,...'(_,.`__)/'.....+

      ''}";
    };
  };
}
