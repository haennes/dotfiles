{
  pkgs,
  globals,
  lib,
  config,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
in
{
  options.my.office.media.mime.enable = mkEnableOption "mime default associations" // {
    default = config.my.office.media.enable;
  };
  config = mkIf config.my.office.media.mime.enable {

    home.packages = with pkgs; [ xdg-utils ];
    xdg.mimeApps =
      let
        associations = {
          # https://developer.mozilla.org/en-US/docs/Web/HTTP/Basics_of_HTTP/MIME_types/Common_types

          # keep-sorted start block=yes

          "application/gzip" = [ "${globals.archive}.desktop" ];
          "application/msword" = [ "${globals.docs}.desktop" ];
          # documents
          "application/pdf" = [ "org.pwmt.zathura.desktop" ];
          "application/vnd.ms-excel" = [ "${globals.docs}.desktop" ];
          "application/vnd.ms-powerpoint" = [ "${globals.docs}.desktop" ];
          "application/vnd.oasis.opendocument.text" = [ "${globals.docs}.desktop" ];
          "application/vnd.openxmlformats-officedocument.presentationml.presentation" = [
            "${globals.docs}.desktop"
          ];
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = [ "${globals.docs}.desktop" ];
          "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = [
            "${globals.docs}.desktop"
          ];
          "application/vnd.rar" = [ "${globals.archive}.desktop" ];
          "application/x-7z-compressed" = [ "${globals.archive}.desktop" ];
          "application/x-bzip" = [ "${globals.archive}.desktop" ];
          "application/x-bzip2" = [ "${globals.archive}.desktop" ];
          "application/x-tar" = [ "${globals.archive}.desktop" ];
          #"application/x-xopp" = [ "${pkgs.xournalpp}/share/applications/com.github.xournalpp.xournalpp.desktop"];
          "application/x-xopp" = [ "com.github.xournalpp.xournalpp.desktop" ];
          # archives
          "application/zip" = [ "${globals.archive}.desktop" ];
          "image/apng" = [ "${globals.image}.desktop" ];
          "image/bmp" = [ "${globals.image}.desktop" ];
          "image/gif" = [ "${globals.image}.desktop" ];
          "image/jpeg" = [ "${globals.image}.desktop" ];
          "image/png" = [ "${globals.image}.desktop" ];
          "image/svg+xml" = [ "${globals.image}.desktop" ];
          "image/tiff" = [ "${globals.image}.desktop" ];
          "image/vnd.microsoft.icon" = [ "${globals.image}.desktop" ];
          "image/webp" = [ "${globals.image}.desktop" ];
          # image
          "inode/directory" = [ "${globals.filemanager}.desktop" ];
          "text/csv" = [ "${globals.docs}.desktop" ];
          "video/mkv" = [ "${globals.video}.desktop" ];
          # video
          "video/mp4" = [ "${globals.video}.desktop" ];
          "video/mpeg" = [ "${globals.video}.desktop" ];
          "video/ogg" = [ "${globals.video}.desktop" ];
          "video/webm" = [ "${globals.video}.desktop" ];
          "video/x-msvideo" = [ "${globals.video}.desktop" ];
          "x-scheme-handler/http" = "firefox-current-workspace.desktop";
          "x-scheme-handler/https" = "firefox-current-workspace.desktop";
          "x-scheme-handler/sgnl" = "signal-desktop.desktop";
          "x-scheme-handler/signalcaptcha" = "signal-desktop.desktop";
          #TODO
          #"inode/directory" = [ "thunar.desktop" ];
          # keep-sorted end
        };
      in
      {
        enable = true;
        associations.added = associations;
        defaultApplications = associations;
      };
  };
}
