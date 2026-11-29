# Vic's sops secret declarations (owned by `./vic/secrets/*` and `./vic/secrets.yaml`).
{ yen, ... }:
let
  bin = file: {
    format = yen.secretFormat.binary;
    sopsFile = file;
  };
  tool = file: {
    sopsKey = baseNameOf file;
    sopsFile = file;
    deploy = false;
  };
in
{
  yen.secret.hello.sopsKey = "hello";
  yen.secret.groq-api-key.sopsKey = "groq_api_key";
  yen.secret.openrouter-api-key.sopsKey = "openrouter_api_key";
  yen.secret.gemini-eco-key.sopsKey = "gemini_eco_key";
  yen.secret.copilot-api-key.sopsKey = "copilot_api_key";
  yen.secret.anthropic-api-key.sopsKey = "anthropic_api_key";
  yen.secret.edge-token = bin ./vic/secrets/edge.token // {
    sopsKey = "edge.token";
  };
  yen.secret.ssh-id-ed25519 = bin ./vic/secrets/mordor // {
    sopsKey = "ssh/id_ed25519";
  };
  yen.secret.ssh-conf = bin ./vic/secrets/ssh-conf // {
    sopsKey = "ssh/sops_ssh_config";
  };
  yen.secret.ssh-localhost-run = bin ./vic/secrets/localhost_run // {
    sopsKey = "ssh/localhost_run";
  };
  yen.secret.alwaysdata-vic = tool ./vic/secrets/alwaysdata-vic;
  yen.secret.gh-recover = tool ./vic/secrets/gh-recover;
  yen.secret.nix-versions = tool ./vic/secrets/nix-versions;
  yen.secret.tangled = tool ./vic/secrets/tangled;
  yen.secret.vix = tool ./vic/secrets/vix;
}
