{
  lib,
  config,
  pkgs,
  ...
}:
let

  inherit (lib)
    mkEnableOption
    mkIf
    mkMerge
    mkOption
    types
    ;
  inherit (config.mine) user;
  cfg = config.mine.apps.firefox;

in
{
  options.mine.apps.firefox = {
    enable = mkEnableOption "Install Firefox";
    enableVicinaeIntegration = mkEnableOption "Install extension for Vicinae integration";
    blockedSites = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = ''
        Additional URL patterns to block in Firefox.
        Uses Firefox WebsiteFilter URL pattern syntax.
      '';
    };
  };

  config = mkMerge [
    (mkIf cfg.enable {
      home-manager.users.${user.name} = {
        programs.firefox = {
          enable = true;
          # TODO: firefox now supports changing keyboard shortcuts in about:keyboard
          # TODO: This is not a home manager moudle so config references the system config, have to think about how to aproach this
          configPath = "${config.home-manager.users.${user.name}.xdg.configHome}/mozilla/firefox";
          profiles = {
            focus = {
              id = 1;
              name = "focus";
              isDefault = false;
            };
            default = {
              id = 0;
              name = "default";
              isDefault = true;
              settings = {
                "sidebar.verticalTabs" = true;
                "sidebar.position_start" = false; # Move sidebar to the right
                "widget.use-xdg-desktop-portal.file-picker" = 1;
                "browser.aboutConfig.showWarning" = false;
                "signon.rememberSignons" = false;
                "browser.tabs.inTitlebar" = 0;
              };
              search = {
                force = true;
                default = "Brave Search";
                privateDefault = "Brave Search";

                engines = {
                  "Brave Search" = {
                    urls = [
                      {
                        template = "https://search.brave.com/search";
                        params = [
                          {
                            name = "q";
                            value = "{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = "https://cdn.search.brave.com/serp/v3/_app/immutable/assets/favicon.D8QUkFNh.ico";
                  };

                  "Nix Packages" = {
                    urls = [
                      {
                        template = "https://search.nixos.org/packages";
                        params = [
                          {
                            name = "query";
                            value = "{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                    definedAliases = [ "@np" ];
                  };

                  "Nix Packages Issuse" = {
                    urls = [
                      {
                        template = "https://github.com/NixOS/nixpkgs/issues";
                        params = [
                          {
                            name = "q";
                            value = "is%3Aissue+state%3Aopen+{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                    definedAliases = [ "@npi" ];
                  };

                  "Nix Options" = {
                    urls = [
                      {
                        template = "https://search.nixos.org/options";
                        params = [
                          {
                            name = "query";
                            value = "{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                    definedAliases = [ "@no" ];
                  };

                  "Nix Discourse" = {
                    urls = [
                      {
                        template = "https://discourse.nixos.org/search";
                        params = [
                          {
                            name = "q";
                            value = "{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                    definedAliases = [ "@nd" ];
                  };

                  "Home Manager" = {
                    urls = [
                      {
                        template = "https://search.nixos.org/options";
                        params = [
                          {
                            name = "source";
                            value = "home_manager";
                          }
                          {
                            name = "query";
                            value = "{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                    definedAliases = [ "@hm" ];
                  };

                  "NixOS Wiki" = {
                    urls = [
                      {
                        template = "https://wiki.nixos.org/w/index.php";
                        params = [
                          {
                            name = "search";
                            value = "{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                    definedAliases = [ "@nw" ];
                  };

                  "Flathub" = {
                    urls = [
                      {
                        template = "https://flathub.org/en/apps/search";
                        params = [
                          {
                            name = "q";
                            value = "{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = "https://dl.flathub.org/assets/_next/public/favicon.svg";
                    definedAliases = [ "@fh" ];
                  };

                  "ProtonDB" = {
                    urls = [
                      {
                        template = "https://www.protondb.com/search";
                        params = [
                          {
                            name = "q";
                            value = "{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = "https://head.protondb.pages.dev/sites/protondb/images/favicon-16x16.png";
                    definedAliases = [ "@pdb" ];
                  };

                  bing.metaData.hidden = true;
                  google.metaData.hidden = true;
                  ddg.metaData.hidden = true;
                  "ebay-pl".metaData.hidden = true;
                  perplexity.metaData.hidden = true;
                  wikipedia.metaData.hidden = true;
                };
              };
            };
          };
        };
      };

      programs.firefox = {
        enable = true;

        # Documented at about:policies and https://firefox-admin-docs.mozilla.org/reference/policies/
        policies = {

          WebsiteFilter = {
            "Block" = cfg.blockedSites;
          };

          ExtensionSettings = {
            # Docs: https://firefox-admin-docs.mozilla.org/reference/policies/extensionsettings/
            # Install url is optional since firefox 153, if ommited it installs the extensions from addons.mozilla.org by id
            # Retrive the extension ID on it's page with button 'Copy add-on ID'

            "*".installation_mode = "blocked";

            "uBlock0@raymondhill.net" = {
              installation_mode = "force_installed";
              updates_disabled = false;
              private_browsing = true;
            };

            # Bitwarden
            "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
              installation_mode = "force_installed";
              updates_disabled = false;
              private_browsing = false;
            };

          };

          DisableTelemetry = true;
          DisableFirefoxStudies = true;
          DontCheckDefaultBrowser = true;
          OverrideFirstRunPage = "";
          OfferToSaveLogins = false;
          PasswordManagerEnabled = false;
          AutofillAddressEnabled = false;
          AutofillCreditCardEnabled = false;
          DisableAccounts = true;
          DisableFirefoxAccounts = true;
          DisableBuiltinPDFViewer = true;
          AIControls.Default.Value = "blocked";
          FirefoxSuggest = {
            WebSuggestions = false;
            SponsoredSuggestions = false;
            ImproveSuggest = false;
            Locked = true;
          };
          NoDefaultBookmarks = true;
          UserMessaging = {
            ExtensionRecommendations = false;
            FeatureRecommendations = false;
            UrlbarInterventions = false;
            SkipOnboarding = true;
            MoreFromMozilla = false;
            FirefoxLabs = false;
            Locked = true;
          };
          FirefoxHome = {
            Search = true;
            TopSites = false;
            SponsoredTopSites = false;
            Highlights = false;
            Pocket = false;
            SponsoredPocket = false;
            Snippets = false;
          };
        };
      };
    })
    (mkIf cfg.enableVicinaeIntegration {
      programs = {
        firefox.policies.ExtensionSettings."firefox@vicinae.com" = {
          installation_mode = "force_installed";
          updates_disabled = false;
          private_browsing = false;
        };
      };
      home-manager.users.${user.name} = {
        programs.vicinae.enableFirefoxIntegration = true;
      };
    })
  ];
}
