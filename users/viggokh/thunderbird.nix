{
  config,
  lib,
  pkgs,
  ...
}:
let
  mailbox = "dev@poellebob.xyz";
  davHost = "dav.poellebob.xyz";
  davMailbox = "https://${davHost}/${lib.replaceStrings [ "@" ] [ "%40" ] mailbox}";
in
{
  programs.thunderbird = {
    enable = true;
    settings = {
      # Disable promotional start page
      "mailnews.start_page.enabled" = false;

      # Disable donation requests and promotional notifications
      "mail.inappnotifications.enabled" = false;
      "mail.inappnotifications.url" = "";

      # Disable commercial email provider offers
      "mail.provider.enabled" = false;
    };
    profiles.default = {
      isDefault = true;
      settings = {
        "spellchecker.dictionary_path" = "${pkgs.hunspellDicts.da_DK}/share/hunspell";
        "spellchecker.dictionary" = "da_DK";
        "calendar.week.start" = 1;
        "calendar.timezone.useSystemTimezone" = true;
        "mailnews.start_page.enabled" = false;
        "mail.inappnotifications.enabled" = false;
        "extensions.getAddons.showPane" = false;
      };
      accountsOrder = [
        "gmail"
        "poellebob"
      ];
      calendarAccountsOrder = [
        "Calender"
        "Helligdage i Danmark"
        "UCL"
      ];
    };
  };

  accounts.email.accounts = {
    gmail = {
      address = "vkirkegaardhelstrup@gmail.com";
      realName = "Viggo Kirkegaard Helstrup";
      flavor = "gmail.com";
      primary = true;
      thunderbird = {
        enable = true;
        settings = id: {
          "mail.server.server_${id}.name" = "vkirkegaardhelstrup@gmail.com";
        };
        perIdentitySettings = id: {
          "mail.identity.id_${id}.reply_on_top" = 1;
        };
      };
    };

    poellebob = {
      address = mailbox;
      realName = "Viggo Kirkegaard Helstrup";
      userName = mailbox;
      # This hostname resolves to Mimer's WireGuard address.
      imap.host = davHost;
      imap.port = 993;
      smtp.host = "mail.poellebob.xyz";
      smtp.port = 465;
      thunderbird = {
        enable = true;
        settings = id: {
          "mail.server.server_${id}.name" = mailbox;
        };
        perIdentitySettings = id: {
          "mail.identity.id_${id}.reply_on_top" = 1;
        };
      };
    };
  };

  # Account names are read-only identifiers in Home Manager and double as the
  # display names Thunderbird shows, so the attribute names carry the titles.
  accounts.calendar.accounts = {
    "Helligdage i Danmark" = {
      remote = {
        type = "caldav";
        url = "https://apidata.googleusercontent.com/caldav/v2/chgisp31dpkn6q13d1nmoqb4c5sk0pridtqn0bjm5phm2r35dpi62shectnmuprcckn66rrd%40virtual/events/";
        userName = "vkirkegaardhelstrup@gmail.com";
      };
      thunderbird = {
        enable = true;
        readOnly = true;
        color = "#c8102e";
        settings = id: {
          "calendar.registry.calendar_${id}.cache.enabled" = false;
          "calendar.registry.calendar_${id}.refreshInterval" = "30";
        };
      };
    };

    Calender = {
      remote = {
        type = "caldav";
        url = "${davMailbox}/34868555-7691-390a-095a-7ee29e73b6c8/";
        userName = mailbox;
      };
      thunderbird = {
        enable = true;
        color = "#f6d32d";
        settings = id: {
          "calendar.registry.calendar_${id}.cache.enabled" = false;
          "calendar.registry.calendar_${id}.refreshInterval" = "30";
          "calendar.registry.calendar_${id}.imip.identity.key" =
            "id_${builtins.hashString "sha256" "poellebob"}";
        };
      };
    };

    UCL = {
      remote = {
        type = "http";
        url = "http://ucl.itslearning.com/Calendar/CalendarFeed.ashx?LocationType=3&LocationID=0&PersonId=502570&CustomerId=3289&ChildId=0&Guid=4ed68faa6e195e23d2015d53bf16f0ca&Culture=da-DK&FavoriteOnly=True";
      };
      thunderbird = {
        enable = true;
        readOnly = true;
        color = "#3584e4";
        settings = id: {
          "calendar.registry.calendar_${id}.refreshInterval" = "30";
          "calendar.registry.calendar_${id}.imip.identity.key" =
            "id_${builtins.hashString "sha256" "poellebob"}";
          # Home Manager writes a null username otherwise, which the
          # Thunderbird preference parser cannot load.
          "calendar.registry.calendar_${id}.username" = "";
        };
      };
    };
  };

  accounts.contact.accounts."Address Book" = {
    remote = {
      type = "carddav";
      url = "${davMailbox}/f4d6b6a1-4bf7-aac7-7eaa-0e9bd81f5c3e/";
      userName = mailbox;
    };
    thunderbird.enable = true;
  };
}
