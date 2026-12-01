{
  config,
  pkgs,
  ...
}:

{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "librewolf.desktop" "org.qutebrowser.qutebrowser.desktop" ];
      "application/xhtml+xml" = [ "librewolf.desktop" "org.qutebrowser.qutebrowser.desktop" ];
      "x-scheme-handler/http" = [ "librewolf.desktop" "org.qutebrowser.qutebrowser.desktop" ];
      "x-scheme-handler/https" = [ "librewolf.desktop" "org.qutebrowser.qutebrowser.desktop" ];
      "x-scheme-handler/about" = [ "librewolf.desktop" ];
      "x-scheme-handler/unknown" = [ "librewolf.desktop" ];

      "x-scheme-handler/mailto" = [ "thunderbird.desktop" ];
      "x-scheme-handler/mid" = [ "thunderbird.desktop" ];
      "x-scheme-handler/webcal" = [ "thunderbird.desktop" ];
      "x-scheme-handler/webcals" = [ "thunderbird.desktop" ];
      "message/rfc822" = [ "thunderbird.desktop" ];
      "text/calendar" = [ "thunderbird.desktop" ];

      "text/plain" = [ "neovide.desktop" "nvim.desktop" ];
      "text/markdown" = [ "nvim.desktop" "neovide.desktop" ];
      "application/json" = [ "neovide.desktop" "nvim.desktop" ];

      "application/pdf" = [ "org.pwmt.zathura-pdf-mupdf.desktop" ];
      "application/epub+zip" = [ "org.pwmt.zathura-pdf-mupdf.desktop" ];
      "application/vnd.comicbook+zip" = [ "org.pwmt.zathura-cb.desktop" ];
      "application/vnd.comicbook-rar" = [ "org.pwmt.zathura-cb.desktop" ];

      "image/png" = [ "org.kde.gwenview.desktop" ];
      "image/jpeg" = [ "org.kde.gwenview.desktop" ];
      "image/gif" = [ "org.kde.gwenview.desktop" ];
      "image/webp" = [ "org.kde.gwenview.desktop" ];
      "image/avif" = [ "org.kde.gwenview.desktop" ];
      "image/svg+xml" = [ "org.inkscape.Inkscape.desktop" ];
      "image/x-xcf" = [ "org.gimp.GIMP.desktop" ];

      "video/mp4" = [ "mpv.desktop" ];
      "video/x-matroska" = [ "mpv.desktop" ];
      "video/vnd.avi" = [ "mpv.desktop" ];
      "video/webm" = [ "mpv.desktop" ];
      "video/quicktime" = [ "mpv.desktop" ];
      "video/mpeg" = [ "mpv.desktop" ];
      "video/x-ms-wmv" = [ "mpv.desktop" ];
      "video/flv" = [ "mpv.desktop" ];
      "audio/mpeg" = [ "mpv.desktop" ];
      "audio/flac" = [ "mpv.desktop" ];
      "audio/ogg" = [ "mpv.desktop" ];
      "audio/wav" = [ "mpv.desktop" ];
      "audio/mp4" = [ "mpv.desktop" ];
      "audio/opus" = [ "mpv.desktop" ];
      "audio/x-aiff" = [ "mpv.desktop" ];

      "application/zip" = [ "org.kde.ark.desktop" ];
      "application/x-tar" = [ "org.kde.ark.desktop" ];
      "application/x-7z-compressed" = [ "org.kde.ark.desktop" ];
      "application/vnd.rar" = [ "org.kde.ark.desktop" ];
      "application/gzip" = [ "org.kde.ark.desktop" ];
      "application/x-xz" = [ "org.kde.ark.desktop" ];
      "application/x-bzip2" = [ "org.kde.ark.desktop" ];
      "application/zstd" = [ "org.kde.ark.desktop" ];
      "application/vnd.efi.iso" = [ "org.kde.ark.desktop" ];

      "application/x-bittorrent" = [ "org.qbittorrent.qBittorrent.desktop" ];
      "x-scheme-handler/magnet" = [ "org.qbittorrent.qBittorrent.desktop" ];
      "x-scheme-handler/stremio" = [ "com.stremio.Stremio.desktop" ];

      "application/x-kicad-project" = [ "org.kicad.kicad.desktop" ];
      "application/x-kicad-schematic" = [ "org.kicad.eeschema.desktop" ];
      "application/x-kicad-pcb" = [ "org.kicad.pcbnew.desktop" ];

      "application/x-ms-dos-executable" = [ "wine.desktop" ];
      "application/x-msdownload" = [ "wine.desktop" ];
      "application/x-msi" = [ "wine.desktop" ];
      "application/vnd.microsoft.portable-executable" = [ "wine.desktop" ];

      "inode/directory" = [ "org.kde.dolphin.desktop" ];

      "x-scheme-handler/discord" = [ "vesktop.desktop" ];
      "x-scheme-handler/steam" = [ "steam.desktop" ];
      "x-scheme-handler/steamlink" = [ "steam.desktop" ];
    };
    associations.added = {
      "x-scheme-handler/magnet" = [ "org.qbittorrent.qBittorrent.desktop" ];
      "application/x-bittorrent" = [ "org.qbittorrent.qBittorrent.desktop" ];
      "x-scheme-handler/discord" = [ "vesktop.desktop" ];
      "x-scheme-handler/steam" = [ "steam.desktop" ];
      "application/x-modrinth-modpack+zip" = [ "org.prismlauncher.PrismLauncher.desktop" ];
      "application/x-msdownload" = [ "wine.desktop" ];
      "application/vnd.microsoft.portable-executable" = [ "wine.desktop" ];
      "application/xhtml+xml" = [
        "librewolf.desktop"
        "org.qutebrowser.qutebrowser.desktop"
        "chromium-browser.desktop"
      ];
      "text/html" = [
        "librewolf.desktop"
        "org.qutebrowser.qutebrowser.desktop"
        "chromium-browser.desktop"
      ];
      "x-scheme-handler/http" = [
        "librewolf.desktop"
        "org.qutebrowser.qutebrowser.desktop"
        "chromium-browser.desktop"
      ];
      "x-scheme-handler/https" = [
        "librewolf.desktop"
        "org.qutebrowser.qutebrowser.desktop"
        "chromium-browser.desktop"
      ];
      "application/pdf" = [ "org.pwmt.zathura-pdf-mupdf.desktop" ];
      "inode/directory" = [ "org.kde.dolphin.desktop" ];
    };
  };
}
