{
  flake-file.inputs = {
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex-rune = {
      url = "github:shuv1337/rex-rune";
    };
  };

  flake.modules.homeManager.rex =
    {
      inputs,
      pkgs,
      hostname,
      ...
    }:
    {
      imports = [
        inputs.rex.homeManagerModules.default
      ];

      home.packages = [
        inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

      xdg.configFile."rex-rune/shortcuts.json".text = builtins.toJSON {
        shortcuts = [
          # Pass literal Ctrl+B through to the terminal
          {
            keys = "ctrl+b>ctrl+b";
            action = "pane.send_key";
            args = {
              key = "ctrl+b";
            };
          }

          # Sessions & UI
          {
            keys = "ctrl+b>s";
            action = "session.switch";
          }
          {
            keys = "ctrl+b>shift+n";
            action = "session.new";
          }
          {
            keys = "ctrl+b>shift+r";
            action = "session.rename";
          }
          {
            keys = "ctrl+b>b";
            action = "client.sidebar.toggle";
          }
          {
            keys = "ctrl+b>space";
            action = "client.palette.toggle";
          }

          # Tabs (tmux windows)
          {
            keys = "ctrl+b>c";
            action = "client.tab.new";
          }
          {
            keys = "ctrl+b>n";
            action = "client.tab.next";
          }
          {
            keys = "ctrl+b>p";
            action = "client.tab.previous";
          }
          {
            keys = "ctrl+b>,";
            action = "client.tab.rename";
          }
          {
            keys = "ctrl+b>shift+x";
            action = "client.tab.close";
          }

          # Panes (splits, focus, resize, zoom, close)
          {
            keys = "ctrl+b>v";
            action = "pane.split";
            args = {
              direction = "right";
            };
          }
          {
            keys = "ctrl+b>-";
            action = "pane.split";
            args = {
              direction = "down";
            };
          }
          {
            keys = "ctrl+b>h";
            action = "pane.focus";
            args = {
              direction = "left";
            };
          }
          {
            keys = "ctrl+b>j";
            action = "pane.focus";
            args = {
              direction = "down";
            };
          }
          {
            keys = "ctrl+b>k";
            action = "pane.focus";
            args = {
              direction = "up";
            };
          }
          {
            keys = "ctrl+b>l";
            action = "pane.focus";
            args = {
              direction = "right";
            };
          }
          {
            keys = "ctrl+b>ctrl+h";
            action = "pane.resize";
            args = {
              direction = "left";
              amount = 5;
            };
          }
          {
            keys = "ctrl+b>ctrl+j";
            action = "pane.resize";
            args = {
              direction = "down";
              amount = 5;
            };
          }
          {
            keys = "ctrl+b>ctrl+k";
            action = "pane.resize";
            args = {
              direction = "up";
              amount = 5;
            };
          }
          {
            keys = "ctrl+b>ctrl+l";
            action = "pane.resize";
            args = {
              direction = "right";
              amount = 5;
            };
          }
          {
            keys = "ctrl+b>z";
            action = "pane.zoom";
          }
          {
            keys = "ctrl+b>x";
            action = "pane.close";
          }
          {
            keys = "ctrl+b>o";
            action = "pane.focus_next";
          }
          {
            keys = "ctrl+b>=";
            action = "pane.balance";
          }

          # Copy mode & search
          {
            keys = "ctrl+b>[";
            action = "pane.copy_mode";
          }
          {
            keys = "ctrl+b>/";
            action = "client.search";
          }
        ]
        ++ builtins.genList (i: {
          keys = "ctrl+b>${toString (i + 1)}";
          action = "client.tab.goto";
          args = {
            index = i + 1;
          };
        }) 9;
      };

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
      };

      programs.rex = {
        enable = true;
        config = ''
          rex.set("resume.trust.agy", {
            command = { "agy", "--conversation", rex.match.uuid },
          })
        '';
      };

      services.rex = {
        enable = true;
        extraListen = [ "tailnet-serve:///run/user/1000/rex/serve.sock" ];
        extraArgs = [ "--tailnet-allow-identified" ];
        tailscale = {
          enable = true;
          hostname = "rex-${hostname}";
        };
      };
    };
}
