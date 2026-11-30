{
  config,
  lib,
  nixosConfig,
  pkgs,
  ...
}:
let
  configDir = "librewolf/librewolf";
  chromeDir = "${configDir}/rlbrejaw.default-1796035583587/chrome";
  sideberyId = "{3c078156-979c-498b-8990-85f7987dd929}";
  extensions = {
    ${sideberyId} = "sidebery";
    "uBlock0@raymondhill.net" = "ublock-origin";
    "jid1-MnnxcxisBPnSXQ@jetpack" = "privacy-badger17";
    "78272b6fa58f4a1abaac99321d503a20@proton.me" = "proton-pass";
    "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = "vimium-ff";
    "addon@darkreader.org" = "darkreader";
  };
in
{
  programs.librewolf = {
    enable = true;
    package = pkgs.librewolf.override {
      appDataDir = "${config.xdg.configHome}/${configDir}";
    };
    policies = {
      Homepage = {
        URL = "about:blank";
        Locked = true;
        StartPage = "homepage-locked";
      };
      NewTabPage = false;
      PasswordManagerEnabled = false;
      OfferToSaveLogins = false;
      ExtensionSettings = lib.mapAttrs (_: slug: {
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
        installation_mode = "normal_installed";
      }) extensions;
      "3rdparty".Extensions.${sideberyId} = builtins.fromJSON (builtins.readFile ./sidebery.json);
    };
  };

  # Home Manager targets the legacy path for both overrides and native messaging.
  mozilla.librewolfNativeMessagingHosts = lib.mkForce [ ];
  xdg.configFile = {
    "${configDir}/librewolf.overrides.cfg".text = ''
      defaultPref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
      defaultPref("sidebar.verticalTabs", false);
      defaultPref("identity.fxaccounts.enabled", true);
      defaultPref("services.sync.engine.addons", true);
      defaultPref("privacy.userContext.enabled", true);
      defaultPref("privacy.userContext.ui.enabled", true);
      defaultPref("browser.tabs.insertAfterCurrent", false);
      defaultPref("browser.tabs.insertRelatedAfterCurrent", false);
      defaultPref("browser.tabs.closeWindowWithLastTab", false);
      defaultPref("browser.tabs.tabmanager.enabled", false);
    '';
  }
  // lib.optionalAttrs (nixosConfig.networking.hostName == "framework13") {
    "${chromeDir}/userChrome.css".text = ''
      #TabsToolbar { visibility: collapse !important; }
      #sidebar-header { display: none !important; }
    '';
    "${chromeDir}/userContent.css".text = ''
      @-moz-document url-prefix("moz-extension://") {
        #nav_bar { display: none !important; }
      }

      @-moz-document url-prefix("moz-extension://") {
        .NewTabBar {
          position: sticky !important;
          bottom: 0 !important;
          z-index: 10 !important;
          background: var(--bg, Canvas) !important;
        }
      }
    '';
  };
}
