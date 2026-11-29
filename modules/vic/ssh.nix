# Vic's personal SSH secrets, sops ssh_config include, and persistent `vini-tunnel` master.
{ yen, ... }:
{
  yen.aspects.vic-ssh = {
    at = yen.aspects.vic-secrets;
    use = [ yen.aspects.sys-ssh-client ];
    secrets = [
      yen.secret.ssh-id-ed25519
      yen.secret.ssh-conf
      yen.secret.ssh-localhost-run
    ];
    homeManager =
      { sops, ... }:
      {
        programs.ssh.includes = [
          "~/.config/sops-nix/secrets/${sops.${yen.secret.ssh-conf.name}.sopsKey}"
        ];
      };
    homeLinux =
      { config, pkgs, ... }:
      {
        systemd.user.services.vini-ssh = {
          Unit = {
            Description = "persistent ssh master connection to vini";
            After = [ "ssh-agent.service" ];
            StartLimitIntervalSec = 0;
          };
          Service = {
            Environment = "SSH_AUTH_SOCK=%t/${config.services.ssh-agent.socket}";
            ExecStart = "${pkgs.openssh}/bin/ssh -N -o BatchMode=yes -o ControlMaster=yes -o ControlPersist=no -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -o ExitOnForwardFailure=yes vini-tunnel";
            Restart = "always";
            RestartSec = 10;
          };
          Install.WantedBy = [ "default.target" ];
        };
      };
  };
}
