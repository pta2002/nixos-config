{ config, pkgs, ... }:
{
  services.vouch-proxy = {
    enable = true;
    configureNginx = false;

    settings = {
      vouch = {
        listen = "0.0.0.0";
        document_root = "";
      };

      oauth = {
        provider = "oidc";
        # TODO: This should be a file
        client_secret = "H4Bg4R1UezJb8XqSNJhhXehh8ktrTewgQhhkSVz3S6SKG3Nb";
        code_challenge_method = "S256";
        token_url = "https://auth.pta2002.com/oauth2/token";
        user_info_url = "https://auth.pta2002.com/oauth2/openid/vouch-panda/userinfo";
        scopes = [
          "openid"
          "profile"
          "email"
        ];
        auth_url = "https://auth.pta2002.com/ui/oauth2";
      };
    };

    clients.pta2002-com = {
      domain = "vouch.pta2002.com";
      port = 9090;

      settings = {
        # Override the module's generated client ID to reuse the existing Kanidm client.
        oauth = {
          client_id = "vouch-panda";
          callback_url = "https://vouch.pta2002.com/auth";
        };

        # kanidm does not really work well otherwise
        vouch = {
          domains = [ "pta2002.com" ];
          jwt = {
            # 1 year. This is internal stuff, it's fine.
            maxAge = 60 * 24 * 365;
          };

          cookie.maxAge = config.services.vouch-proxy.clients.pta2002-com.settings.vouch.jwt.maxAge;
        };
      };
    };
  };

  systemd.services.vouch-pta2002-com = {
    environment.VOUCH_ROOT = "/var/lib/vouch-pta2002-com";
    serviceConfig.LoadCredential = [ "jwtSecret:${config.age.secrets.vouch-secret.path}" ];
    preStart = ''
      ${pkgs.coreutils}/bin/install -Dm600 "$CREDENTIALS_DIRECTORY/jwtSecret" "$STATE_DIRECTORY/config/secret"
    '';
  };

  services.kanidm.provision = {
    groups.proxy_users.members = [ "pta2002" ];

    systems.oauth2.vouch-panda = {
      originLanding = "https://vouch.pta2002.com/";
      originUrl = "https://vouch.pta2002.com/auth";
      displayName = "Proxy (Panda)";
      scopeMaps.proxy_users = [
        "openid"
        "email"
        "profile"
      ];
    };
  };

  services.cloudflared.tunnels."${config.cluster.role.auth.name}-tunnel".ingress = {
    "vouch.pta2002.com".service =
      "http://localhost:${toString config.services.vouch-proxy.clients.pta2002-com.port}";
  };

  age.secrets.vouch-secret.rekeyFile = ../../secrets/vouch-proxy.age;
}
