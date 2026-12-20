{
  config,
  lib,
  pkgs,
  ...
}:
let
  configDir = "librewolf/librewolf";
  profileRoot = "${config.xdg.configHome}/${configDir}";
  defaultProfilesIni = pkgs.writeText "librewolf-profiles.ini" ''
    [General]
    StartWithLastProfile=1
    Version=2

    [Profile0]
    Name=default
    IsRelative=1
    Path=default
    Default=1
  '';
  bwLiteId = "bw-lite@bensarmiento.com";
  keyguardId = "browser@keyguard.dev";
  sideberyId = "{3c078156-979c-498b-8990-85f7987dd929}";
  sideberySidebarId = "${lib.replaceStrings [ "{" "}" ] [ "_" "_" ] sideberyId}-sidebar-action";
  pinnedExtensions = [
    bwLiteId
    sideberyId
    "uBlock0@raymondhill.net"
  ];
  extensions = {
    ${sideberyId} = "sidebery";
    "uBlock0@raymondhill.net" = "ublock-origin";
    "jid1-MnnxcxisBPnSXQ@jetpack" = "privacy-badger17";
    ${bwLiteId} = "bw-lite";
    "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = "vimium-ff";
    "chrome-mask@overengineer.dev" = "chrome-mask";
    "vpn@proton.ch" = "proton-vpn-firefox-extension";
    "firefoxpwa@filips.si" = "pwas-for-firefox";
    "kde-connect@0xc0dedbad.com" = "kde_connect";
    "plasma-browser-integration@kde.org" = "plasma-integration";
    "{ddc62400-f22d-4dd3-8b4a-05837de53c2e}" = "read-aloud";
    "{74145f27-f039-47ce-a470-a662b129930a}" = "clearurls";
    "@contain-facebook" = "facebook-container";
    "danish@dictionaries.addons.mozilla.org" = "dansk-ordbog";
  };
in
{
  programs.librewolf = {
    enable = true;
    package = pkgs.librewolf.override {
      appDataDir = profileRoot;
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
      ExtensionSettings = lib.mapAttrs (
        id: slug:
        let
          pinned = builtins.elem id pinnedExtensions;
        in
        {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
          installation_mode = if pinned then "force_installed" else "normal_installed";
          default_area = if pinned then "navbar" else "menupanel";
        }
      ) extensions // {
        ${keyguardId}.installation_mode = "blocked";
        "addon@darkreader.org".installation_mode = "blocked";
        "78272b6fa58f4a1abaac99321d503a20@proton.me".installation_mode = "blocked";
      };
      # Let Sidebery persist its own layout: v5.7 waits for a local one even when managed.
      "3rdparty".Extensions.${sideberyId} = builtins.fromJSON (builtins.readFile ./sidebery.json);
    };
  };

  # Home Manager targets the legacy path for both overrides and native messaging.
  mozilla.librewolfNativeMessagingHosts = lib.mkForce [ ];

  # LibreWolf discovers Mozilla native hosts separately from its profile directory.
  home.file.".mozilla/native-messaging-hosts/firefoxpwa.json".source =
    "${pkgs.firefoxpwa-unwrapped}/lib/mozilla/native-messaging-hosts/firefoxpwa.json";

  xdg.configFile = {
    "${configDir}/librewolf.overrides.cfg".text = ''
      lockPref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
      // Read the desktop's appearance even when GTK uses a light theme.
      defaultPref("widget.use-xdg-desktop-portal.settings", 1);
      // RFP forces light mode on websites. Use FPP with only the color-scheme target excluded.
      defaultPref("privacy.resistFingerprinting", false);
      defaultPref("privacy.fingerprintingProtection", true);
      defaultPref("privacy.fingerprintingProtection.overrides", "+AllTargets,-CSSPrefersColorScheme");
      // Keep website logins across restarts without disabling other shutdown cleanup.
      defaultPref("privacy.clearOnShutdown_v2.cookiesAndStorage", false);
      lockPref("sidebar.position_start", false);
      lockPref("sidebar.revamp", false);
      lockPref("sidebar.verticalTabs", false);
      lockPref("browser.toolbars.bookmarks.visibility", "never");
      lockPref("browser.fireButton.enabled", false);
      lockPref("browser.translations.neverTranslateLanguages", "da");
      defaultPref("identity.fxaccounts.enabled", true);
      defaultPref("services.sync.engine.addons", true);
      defaultPref("privacy.userContext.enabled", true);
      defaultPref("privacy.userContext.ui.enabled", true);
      defaultPref("browser.tabs.insertAfterCurrent", false);
      defaultPref("browser.tabs.insertRelatedAfterCurrent", false);
      defaultPref("browser.tabs.closeWindowWithLastTab", false);
      defaultPref("browser.tabs.tabmanager.enabled", false);
    '';

    "${configDir}/userChrome.css".text = ''
      #TabsToolbar { display: none !important; }
      #sidebar-header { display: none !important; }
      #nav-bar #fxa-toolbar-menu-button { display: none !important; }

      #browser:has(> #sidebar-box[sidebarcommand="${sideberySidebarId}"]:not([hidden])) {
        & > #sidebar-box {
          padding-inline: 0 !important;
        }

        & > #sidebar-box,
        & > #sidebar-box #sidebar {
          border-radius: 0 !important;
        }
      }

      #sidebar-button,
      #wrapper-sidebar-button,
      #viewSidebarMenuMenu,
      #sidebar-reverse-position,
      #sidebar-context-menu-hide-sidebar,
      #sidebar-context-menu-customize-sidebar,
      #sidebar-context-menu-enable-vertical-tabs,
      #sidebar-context-menu-unpin-extension,
      #toolbar-context-customize-sidebar,
      #toolbar-context-toggle-vertical-tabs,
      #sidebarRevampSeparator {
        display: none !important;
      }

      /* Keep layout commands out of the menus without hiding extension actions. */
      [command="cmd_CustomizeToolbars"],
      [observes="cmd_CustomizeToolbars"],
      #viewToolbarsMenu,
      #viewToolbarsMenuSeparator,
      #customizationMenuSeparator,
      #toolbar-context-move-to-panel,
      #toolbar-context-remove-from-toolbar,
      #toolbar-context-pin-to-toolbar,
      #toolbar-context-always-show-extensions-button,
      #unified-extensions-context-menu-pin-to-toolbar,
      #unified-extensions-context-menu-move-widget-up,
      #unified-extensions-context-menu-move-widget-down,
      #unified-extensions-context-menu .unified-extensions-context-menu-management-separator,
      [data-l10n-id="bookmarks-tools-toolbar-visibility-panel"],
      [data-l10n-id="bookmarks-tools-toolbar-visibility-menuitem"] {
        display: none !important;
      }
    '';

    "${configDir}/userContent.css".text = ''
      @-moz-document url-prefix("about:preferences") {
        setting-group[groupid="browserLayout"] { display: none !important; }
      }
    '';
  };

  # Seed a new registry without replacing LibreWolf's existing profiles or their CSS.
  home.activation.librewolfChrome = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    librewolfRoot=${lib.escapeShellArg profileRoot}
    linkLibreWolfChrome() {
      local chrome="$1/chrome" sheet
      for sheet in userChrome.css userContent.css; do
        if [ ! -e "$chrome/$sheet" ] && [ ! -L "$chrome/$sheet" ]; then
          run mkdir -p -- "$chrome"
          run ln -s -- "$librewolfRoot/$sheet" "$chrome/$sheet"
        fi
      done
    }

    if [ ! -e "$librewolfRoot/profiles.ini" ] && [ ! -L "$librewolfRoot/profiles.ini" ]; then
      linkLibreWolfChrome "$librewolfRoot/default"
      run cp --no-preserve=mode --update=none -- ${defaultProfilesIni} "$librewolfRoot/profiles.ini"
    fi

    for prefs in "$librewolfRoot"/*/prefs.js; do
      [ -f "$prefs" ] || continue
      linkLibreWolfChrome "''${prefs%/prefs.js}"
    done
  '';
}
