# Trust labels by file path prefix (lower trust = higher scrutiny under `agent/floor`).
{
  yen.labels = {
    "yen-modules/" = {
      trust = 3;
    };
    "modules/" = {
      trust = 3;
    };
    "vic/ai/" = {
      trust = 2;
    };
    "agent/" = {
      trust = 1;
    };
  };
}
