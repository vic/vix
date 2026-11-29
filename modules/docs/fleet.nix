# Vix docs site: instantiates the reusable `yen.kits.docs-site` kit with Vix's sections.
{
  yen,
  ...
}:
{
  yen.helpers.vixDocs = yen.helpers.docs;

  yen.docSection = {
    home = {
      title = "Home";
      order = 0;
    };
    architecture = {
      title = "Architecture";
      order = 1;
    };
    fleet = {
      title = "Live Fleet";
      order = 2;
    };
    verify = {
      title = "Verification & Recipes";
      order = 3;
    };
  };

  yen.assemblies.vix-docs = yen.kits.docs-site {
    site = {
      at = yen.root;
      settings = {
        name = "Vix";
        branches = [
          "yen"
          "main"
        ];
        machinesRoute = "fleet/machines";
        emitPagesWorkflow = true;
      };
    };
  };
}
