{config, ...}: {
  modules.endpoints.atuin = {
    port = config.services.atuin.port;
    clients = ["caroline" "kleiner"];
  };

  services.atuin = {
    enable = true;
    host = config.modules.endpoints.atuin.host;
    # Reaches PostgreSQL over its socket with peer auth, so it needs no password secret
    database.createLocally = true;
  };
}
