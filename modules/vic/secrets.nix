# Vic's personal sops secrets, templates, ssh key symlinks, and sops helper packages.
{
  yen,
  at,
  inputs,
  ...
}:
{
  yen.aspects.vic-secrets = {
    flake-file.inputs.sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    secrets = [
      yen.secret.hello
      yen.secret.groq-api-key
      yen.secret.openrouter-api-key
      yen.secret.gemini-eco-key
      yen.secret.copilot-api-key
      yen.secret.anthropic-api-key
      yen.secret.edge-token
    ];
    homeManager =
      {
        secrets,
        sops,
        config,
        pkgs,
        lib,
        ...
      }:
      {
        imports = [ inputs.sops-nix.homeManagerModules.sops ];
        home.packages = [ pkgs.sops ];
        home.activation.link-ssh-id =
          lib.hm.dag.entryAfter
            [
              "check-checkout"
              "sops-nix"
              "reloadSystemd"
            ]
            ''
              run ln -sf "${config.sops.secrets."ssh/id_ed25519".path}" \
                $HOME/.ssh/id_ed25519
              run ln -sf "${config.sops.secrets."ssh/localhost_run".path}" \
                $HOME/.ssh/id_localhost_run
            '';
        home.file.".config/direnv/lib/use_vix_llm.sh".text = ''
          use_vix_llm() {
            source $HOME/.config/sops-nix/secrets/rendered/llm_apis.env
          }
        '';
        home.file.".envrc".text = ''
          use vix_llm
        '';
        sops = {
          age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
          age.sshKeyPaths = [ ];
          age.generateKey = false;
          defaultSopsFile = ./secrets.yaml;
          validateSopsFiles = true;
          secrets = yen.helpers.sopsSecrets sops secrets;
          templates = {
            "hello.toml".content = ''
              hello = "Wooo ${config.sops.placeholder.hello} Hoo";
            '';
            "llm_apis.env".content = ''
              export OPENROUTER_API_KEY="${config.sops.placeholder.openrouter_api_key}"
              export GEMINI_API_KEY="${config.sops.placeholder.gemini_eco_key}"
              export OPENAI_API_KEY="${config.sops.placeholder.copilot_api_key}"
              export ANTHROPIC_API_KEY="${config.sops.placeholder.anthropic_api_key}"
              export GROQ_API_KEY="${config.sops.placeholder.groq_api_key}"
            '';
          };
        };
      };
  };

  yen.aspects.sec-ops = {
    at = at.all [
      yen.aspects.vic-full
      yen.aspects.vic-secrets
    ];
    homeManager =
      { out, pkgs, ... }:
      (own: {
        home.packages = [
          own.vic-sops-get
          own.vic-sops-rotate
        ];
      })
        (yen.helpers.own out pkgs);
  };
}
