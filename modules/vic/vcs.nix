# Vic's personal VCS tweaks (`/vic` git ignore and `~/hk/jjui` upstream scope).
{ yen, ... }:
{
  yen.aspects.vic-vcs = {
    at = yen.aspects.vic-headless;
    git-ignores = [ "/vic" ];
    homeManager.programs.jujutsu.settings."--scope" = [
      {
        "--when".repositories = [ "~/hk/jjui" ];
        revsets.log = "default()";
        revset-aliases = {
          "trunk()" = "main@idursun";
          "vic" = "remote_bookmarks('', 'vic')";
          "idursun" = "remote_bookmarks('', 'idursun')";
          "default()" =
            "coalesce( trunk(), root() )::present(@) | ancestors(visible_heads() & recent(), 2) | idursun | vic";
        };
        aliases.n = [
          "new"
          "main@idursun"
        ];
      }
    ];
  };
}
