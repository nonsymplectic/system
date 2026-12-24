# Media viewer applications feature
# Home Manager only - document and media viewers
{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}: let
  cfg = config.features.viewers;
  ui = config.my.ui;
  epr-launcher = pkgs.writeShellScript "epr-launcher" ''
    file="$1"
    printf '\033]0;epr - %s\007' "$(basename "$file")"
    exec ${pkgs.epr}/bin/epr "$file"
  '';

  arXiv-viewer = pkgs.writeShellScript "arXiv-viewer" ''
    slug=''${1##*/}
    slug=''${slug%.pdf}
    dest="/tmp/arXiv_$slug.pdf"

    ${pkgs.wget}/bin/wget --user-agent=Lynx \
      -O "$dest" "https://arxiv.org/pdf/$slug.pdf"

    exec ${pkgs.zathura}/bin/zathura "$dest"
  '';

  newsboat-opener = pkgs.writeShellScript "newsboat-opener" ''
    url="$1"
    case "$url" in
      *arxiv*) exec ${pkgs.util-linux}/bin/setsid -f ${arXiv-viewer} "$url" ;;
      *) exec ${pkgs.util-linux}/bin/setsid -f ${pkgs.xdg-utils}/bin/xdg-open "$url" ;;
    esac
  '';

  feeds = [
    {
      name = "AI Paper Digest";
      url = "https://amarcu.github.io/ai-paper-digest/feed.xml";
    }
    {
      name = "ArXiv AI";
      url = "https://rss.arxiv.org/rss/cs.LG+stat.ML+cs.AI+cs.CL";
    }
    {
      name = "ArXiv Math";
      url = "https://rss.arxiv.org/rss/math.PR+math.FA+math.ST+math.OC+math.NA";
    }
    {
      name = "陶哲轩 Blog";
      url = "https://terrytao.wordpress.com/feed/";
    }
    {
      name = "HN Front Page";
      url = "https://hnrss.org/frontpage";
    }
    {
      name = "Nathan Lambert Blog";
      url = "https://www.interconnects.ai/feed";
    }
  ];
in {
  options.features.viewers = {
    enable = lib.mkEnableOption "Media viewer applications";
    freetube = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Include freetube";
    };

    spotify = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Include Spotify-Player";
    };

    ranger = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Include ranger file viewer";
    };

    newsboat = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Include newsboat feed reader";
    };

    defaultPdfViewer = lib.mkOption {
      type = lib.types.enum [
        "zathura"
        "none"
      ];
      default = "zathura";
      description = "Default PDF viewer for XDG MIME associations";
    };

    defaultEpubViewer = lib.mkOption {
      type = lib.types.enum [
        "epr"
        "none"
      ];
      default = "epr";
      description = "Default Epub viewer for XDG MIME associations";
    };

    defaultImageViewer = lib.mkOption {
      type = lib.types.enum [
        "imv"
        "none"
      ];
      default = "imv";
      description = "Default Image viewer for XDG MIME associations";
    };
  };

  config = lib.mkIf cfg.enable {
    home-manager.sharedModules = [
      {
        # non HM
        home.packages = with pkgs; [vlc epr];

        # Document viewer
        programs.zathura = {
          enable = true;
          options = {
            font = "monospace normal ${toString ui.font.size}";
          };
        };

        # epr epub reader needs its own .desktop entry
        xdg.desktopEntries.epr = {
          name = "epr";
          genericName = "EPUB Reader";
          comment = "Read EPUB books in the terminal with EPR";
          exec = "${pkgs.foot}/bin/foot ${epr-launcher} %f";
          terminal = false; # Foot will handle the terminal
          mimeType = ["application/epub+zip"];
          categories = ["Office" "Viewer"];
        };

        # Video player
        programs.mpv = {
          enable = true;
          config = {
            sub-scale = 1.5;
            sub-pos = 0;
          };
        };

        programs.freetube = {
          enable = cfg.freetube;
          package = pkgsUnstable.freetube;
          settings =
            {
              checkForUpdates = false;

              useSponsorBlock = true;
              sponsorBlockShowSkippedToast = true;

              showDistractionFreeTitles = true;
              useDeArrowTitles = true;
              useDeArrowThumbnails = true;

              landingPage = "history";
              hideTrendingVideos = true;
              hideSubscriptionsShorts = true;
              hideSubscriptionsCommunity = true;
              hideActiveSubscriptions = true;

              hideCommentLikes = true;
              hideCommentPhotos = true;

              hideLiveChat = true;
              hideHeaderLogo = true;

              enableSubtitlesByDefault = true;
              uiScale = 175;
            }
            // lib.genAttrs ["sponsorBlockSponsor" "sponsorBlockSelfPromo" "sponsorBlockInteraction" "sponsorBlockMusicOffTopic" "sponsorBlockIntro" "sponsorBlockOutro"]
            (_: {
              color = "Red";
              skip = "autoSkip";
            });
        };

        # File viewers
        programs.ranger.enable = cfg.ranger;
        programs.bash.shellAliases = lib.mkIf (cfg.ranger) {ra = "ranger";};

        # Feed viewers
        programs.newsboat = {
          enable = cfg.newsboat;
          urls =
            map (f: {
              inherit (f) url;
              tags = [f.name];
              title = f.name;
            })
            feeds;
          browser = "${newsboat-opener}";
          extraConfig = ''
            show-read-feeds no
            show-read-articles no
            auto-reload yes
            reload-time 60
            reload-threads 4

            # jk - move up/down
            unbind-key j
            unbind-key k
            bind-key j down
            bind-key k up

            # hl - move in/out of feeds/articles
            bind-key h quit
            bind-key l open

            # q quits the program
            unbind-key q
            bind-key q hard-quit

            # g/G to go to top/bottom
            unbind-key g
            unbind-key G
            bind-key g home
            bind-key G end

            # f to follow links (like qutebrowser)
            unbind-key f
            bind-key f goto-url
          '';
        };

        # Image viewers
        programs.imv.enable = true;

        # Spotify
        programs.spotify-player = {
          enable = cfg.spotify;
          settings = {
            notify_timeout_in_secs = 5;
            enable_audio_visualization = false;
            play_icon = "[PLAY]";
            pause_icon = "[PAUSE]";
            liked_icon = "[LIKED]";
            device = {
              name = config.networking.hostName;
              type = "computer";
              volume = 100;
            };
            cover_img_length = 0;
          };
        };

        xdg.desktopEntries.spotify = {
          name = "spotify";
          genericName = "Music Player";
          comment = "Spotify TUI";
          exec = "${pkgs.foot}/bin/foot -T spotify spotify_player";
          terminal = false; # Foot will handle the terminal
          categories = ["Music" "Viewer"];
        };

        # Set MIME association
        xdg.mimeApps.defaultApplications = lib.mkMerge [
          (lib.mkIf (cfg.defaultPdfViewer == "zathura") {
            "application/pdf" = "org.pwmt.zathura.desktop";
          })

          (lib.mkIf (cfg.defaultEpubViewer == "epr") {
            "application/epub+zip" = "epr.desktop";
          })

          (lib.mkIf (cfg.defaultImageViewer == "imv") {
            "image/png" = "imv.desktop";
            "image/jpeg" = "imv.desktop";
            "image/webp" = "imv.desktop";
            "image/gif" = "imv.desktop";
            "image/svg+xml" = "imv.desktop";
            "image/tiff" = "imv.desktop";
          })
        ];
      }
    ];
  };
}
