{
  inputs,
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.modules.system.programs.nixcord;
in {
  imports = [inputs.nixcord.homeModules.default];

  config = lib.mkIf cfg.enable {
    programs.nixcord = {
      enable = true;
      equibop.enable = true;

      discord.enable = false;

      quickCss = ''
        :root {
          --font-primary: "JetBrainsMono Nerd Font", monospace;
          --font-display: "JetBrainsMono Nerd Font", monospace;
          --font-headline: "JetBrainsMono Nerd Font", monospace;
          --font-code: "JetBrainsMono Nerd Font", monospace;
        }
      '';

      config = {
        useQuickCss = true;
        plugins = {
          consoleJanitor = {
            enable = true;
            disableLoggers = true;
            disableSpotifyLogger = true;
          };
          messageLoggerEnhanced = {
            enable = true;
            cacheMessagesFromServers = true;
            hideMessageFromMessageLoggers = true;
            ignoreBots = true;
            ignoreSelf = true;
            saveImages = true;
            showWhereMessageIsFrom = true;
          };
          autoDndWhilePlaying = {
            enable = true;
            statusToSet = "dnd";
          };
          newGuildSettings = {
            enable = true;
            events = true;
            everyone = true;
          };
          customRpc.enable = true;
          alwaysTrust.enable = true;
          clearUrls.enable = true;
          iRememberYou.enable = true;
          messageNotifier.enable = true;
          neverPausePreviews.enable = true;
          fakeNitro.enable = true;
        };
      };
    };
  };
}
