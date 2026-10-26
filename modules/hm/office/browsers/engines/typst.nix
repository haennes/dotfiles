{ updateInterval, favicon, ... }:
{
  "typst-sym" = {
    urls = [
      {
        template = "https://typst.app/docs/reference/symbols/sym?query={searchTerms}";
      }
    ];
    definedAliases = [
      # keep-sorted start sticky_comments=no block=yes
      "<ty"
      "<typ"
      "<typs"
      "<typsym"
      "<tys"
      # keep-sorted end
    ];
    icon = favicon "typst.app";
    inherit updateInterval;
  };

  "typst-emoji" = {
    urls = [
      {
        template = "https://typst.app/docs/reference/symbols/emoji?query={searchTerms}";
      }
    ];
    definedAliases = [
      # keep-sorted start sticky_comments=no block=yes
      "<tye"
      "<type"
      "<typemoji"
      # keep-sorted end
    ];
    icon = favicon "typst.app";
    inherit updateInterval;
  };

  "typst-universe" = {
    urls = [ { template = "https://typst.app/universe/search?q={searchTerms}"; } ];
    definedAliases = [
      # keep-sorted start sticky_comments=no block=yes
      "<typu"
      "<typuniverse"
      "<tyu"
      # keep-sorted end
    ];
    icon = favicon "typst.app";
    inherit updateInterval;
  };

  "typst-snips" = {
    urls = [ { template = "https://snippyst.com/snippets?search={searchTerms}&sortBy=createdAt&sortOrder=desc&tags=%5B%5D&versions=%5B%5D"; } ];
    definedAliases = [
      # keep-sorted start sticky_comments=no block=yes
      "<typsnip"
      # keep-sorted end
    ];
    icon = favicon "typst.app";
    inherit updateInterval;
    
  };

}
