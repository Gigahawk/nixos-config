# edit this configuration file to define what should be installed on
# your system.  help is available in the configuration.nix(5) man page
# and in the nixos manual (accessible by running `nixos-help`).
{
  config,
  pkgs,
  inputs,
  ports,
  ...
}:
{
  imports = [ ];

  # Sometimes to deal with issues like a web server bound only to
  # localhost it's useful to have an xserver running so that we
  # can run a web browser or whatever
  services.xserver = {
    enable = true;
    desktopManager = {
      xterm.enable = false;
      xfce.enable = true;
    };
  };
  services.displayManager.defaultSession = "xfce";

  services.ghidra-server = {
    enable = true;
    host = "ptolemy";
    directory = "/mnt/pool/ghidra-server";
  };

  virtualisation.oci-containers.backend = "docker";

  services.avahi = {
    enable = true;
    # TODO: figure out what any of this does
    nssmdns4 = true;
    openFirewall = true;
    publish = {
      enable = true;
      userServices = true;
    };
  };
  services.printing = {
    enable = true;
    webInterface = true;
    stateless = true;
    startWhenNeeded = false;
    logLevel = "debug";
    listenAddresses = [ "*:${toString ports.cups}" ];
    # TODO: is there a better way to secure this?
    allowFrom = [ "all" ];
    browsing = true;
    defaultShared = true;
    openFirewall = true;
    drivers = with pkgs; [
      gutenprint
      gutenprintBin
      foomatic-db-ppds-withNonfreeDb
      foo2zjs
    ];
  };

  hardware.printers = {
    ensurePrinters = [
      {
        name = "Xerox_WorkCentre_6015NI";
        description = "Xerox WorkCentre 6015NI";
        location = "Home";
        deviceUri = "usb://Xerox/WorkCentre%206015NI?serial=BD1028394&interface=1";
        model = "Xerox-WorkCentre_6015.ppd.gz";
        ppdOptions = {
          PageSize = "letter";
        };
      }
    ];
    ensureDefaultPrinter = "Xerox_WorkCentre_6015NI";
  };

  services.homepage-dashboard = {
    enable = true;
    listenPort = ports.homepage-dashboard;
    openFirewall = true;
    allowedHosts = "localhost:${toString ports.homepage-dashboard},ptolemy:${toString ports.homepage-dashboard}";
    services = [
      {
        "Services" = [
          {
            "Inventree" = {
              description = "Parts database";
              href = "http://ptolemy:${toString ports.inventree}/";
            };
          }
          {
            "Immich" = {
              description = "Photo gallery";
              href = "http://ptolemy:${toString ports.immich}/";
            };
          }
          {
            "Netdata" = {
              description = "System performance metrics";
              href = "http://ptolemy:${toString ports.netdata}/";
            };
          }
          {
            "Gitea" = {
              description = "Git server";
              href = "http://ptolemy:${toString ports.gitea}/";
            };
          }
          {
            "Jellyfin" = {
              description = "Media server";
              href = "http://ptolemy:${toString ports.jellyfin}/";
            };
          }
          {
            "Paperless" = {
              description = "Documents manager";
              href = "http://ptolemy:${toString ports.paperless}/";
            };
          }
          {
            "FFMWheel (ReWheel)" = {
              description = "OneWheel firmware modification tools";
              href = "http://ptolemy:${toString ports.rewheel}/";
            };
          }
        ];
      }
    ];
  };

  services.inventree-flake = {
    enable = true;

    bindIp = "0.0.0.0";
    bindPort = ports.inventree;

    config = {
      site_url = "http://ptolemy.neon-chameleon.ts.net:${toString ports.inventree}";
      allowed_hosts = [ "*" ];
      auto_update = true;
      database = {
        ENGINE = "sqlite";
        NAME = "/mnt/pool/inventree-data/database.sqlite";
        OPTIONS = {
          # HACK: hopefully workaround database is locked errors
          # https://docs.djangoproject.com/en/dev/ref/databases/#database-is-locked-errors
          "timeout" = 120;
        };
      };
      global_settings = {
        # Disable registration, we are managing users declaratively
        LOGIN_ENABLE_REG = false;
      };
      debug = true;
      social_backends = [ ];
      social_providers = { };
      secret_key_file = config.age.secrets.inventree-secret.path;
      static_root = "/mnt/pool/inventree-data/static";
      static_i18_root = "/mnt/pool/inventree-data/static_i18";
      media_root = "/mnt/pool/inventree-data/media";
      backup_dir = "/mnt/pool/inventree-data/backup";
      plugins_enabled = true;
    };

    pluginWorkspace = ./inventree-ws;
    pluginOverrides = ./inventree-ws/plugin-overrides.nix;

    users = {
      jasper = {
        email = "jasperchan515@gmail.com";
        is_superuser = true;
        password_file = config.age.secrets.inventree-jasper.path;
      };
    };
  };
  services.inventreeBackup = {
    enable = true;
    backupPath = "/mnt/pool/inventree-data/git-backup";

    enablePush = true;
    pushRemote = "Gigahawk/inventree-backup-ptolemy";
    patFile = config.age.secrets.inventree-backup-pat.path;
  };

  services.cypress-ticket-scraper = {
    enable = true;
    dataDir = "/mnt/pool/cypress-ticket-data";
  };

  # Emulated systems for building
  boot.binfmt.emulatedSystems = [
    "aarch64-linux"
  ];

  nix.settings.system-features = [
    "nixos-test"
    "benchmark"
    "big-parallel"
    "kvm"
  ];

  networking.hostName = "ptolemy";
  networking.firewall.allowedTCPPorts = [
    ports.wsdd-tcp
    ports.netdata
    ports.jellyfin
    ports.dawarich
  ];
  networking.firewall.allowedUDPPorts = [
    ports.wsdd-udp
  ];

  # This is a server, disable sleep
  powerManagement.enable = false;
  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  # Reset on crash?
  systemd.settings.Manager = {
    WatchdogDevice = "/dev/watchdog";
    RuntimeWatchdogSec = "30s";
    RebootWatchdogSec = "600s";
    KExecWatchdogSec = "600s";
  };

  environment.systemPackages = with pkgs; [
    mergerfs
    mergerfs-tools
  ];

  snapraidSettings = {
    dataDisks = {
      d0 = "/mnt/data0";
      d1 = "/mnt/data1";
      # d2 = "/mnt/data2";
    };
    parityFiles = [
      "/mnt/parity0/snapraid0.parity"
    ];
    stopServices = [
      # TODO: find out if the server will recover on it's own if we only shut
      # off postgres
      "postgresql.service"

      # Immich
      "immich-server.service"
      "immich-machine-learning.service"

      # Paperless
      "paperless-consumer.service"
      "paperless-scheduler.service"
      "paperless-task-queue.service"
      "paperless-web.service"

      # Gitea
      "gitea.service"

      # Dawarich
      # "dawarich-init-db.service" # Surely this is not needed
      "dawarich-sidekiq-all.service"
      "dawarich-web.service"

      # Inventree tends to fail for some reason, put it at the end
      "inventree-cluster.service"
      "inventree-server.service"
    ];
  };

  syncthingSettings = {
    guiPassword = "$2a$10$mPe007buYdatkjXt9w71cu8XBuBACsAHgQ0oLEfacIqUeNOt6Dok6";
    folders = {
      Music.path = "/mnt/pool/Music";
      Documents.path = "/mnt/pool/Documents";
      Homework.path = "/mnt/pool/Homework";
      remarkable_sync.path = "/mnt/pool/remarkable_sync";
      pdf2remarkable.path = "/mnt/pool/pdf2remarkable";
    };
  };

  services.samba-wsdd.enable = true;
  services.samba = {
    enable = true;
    package = pkgs.samba4Full;
    openFirewall = true;
    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "server string" = "Samba %v on (%h)";
        "server role" = "standalone server";
        "security" = "user";
        "unix extensions" = "yes";

        # idk if this needs to be set
        # netbios name = ptolemy

        # idk disabled in the example
        # use sendfile = yes
        # max protocol = smb2

        # Printing
        "load printers" = "yes";
        "printing" = "cups";
        "printcap name" = "cups";

        "hosts allow" = "0.0.0.0/0";
        # hosts allow = 192.168.1. 192.168.0. 192.168.56. 127.0.0.1 localhost
        # hosts deny = 0.0.0.0/0

        # guest account = jasper
        "map to guest" = "never";
      };

      pool = {
        path = "/mnt/pool";
        browseable = "yes";
        "read only" = "no";
        #"guest ok" = "yes";

        "create mask" = "0644";
        "directory mask" = "0755";

        "valid users" = "jasper";
        "force user" = "jasper";
        "force group" = "users";
      };
      printers = {
        comment = "All Printers";
        path = "/var/spool/samba";
        public = "yes";
        browseable = "yes";
        "guest ok" = "yes";
        writable = "no";
        printable = "yes";
        "create mode" = 0700;
      };
    };
  };
  services.samba-users = {
    enable = true;
    users = {
      jasper = {
        password_file = config.age.secrets.samba-password.path;
      };
    };
  };

  services.immich = {
    enable = true;
    host = "0.0.0.0";
    port = ports.immich;
    mediaLocation = "/mnt/pool/immich/photos";
    accelerationDevices = null;
    machine-learning = {
      enable = true;
    };
    settings = {
      newVersionCheck.enabled = false;
      backup.database = {
        enabled = true;
      };
      logging = {
        enabled = true;
        level = "verbose";
      };
      trash = {
        enabled = true;
      };
    };
  };
  users.users.immich = {
    extraGroups = [
      "video"
      "render"
    ];
    home = "/var/lib/immich";
    createHome = true;
  };

  services.postgresql = {
    dataDir = "/mnt/pool/postgres";
    package = pkgs.postgresql_15;
  };
  # Temporarily enable postgres for backup restore
  # The extensions are needed to prevent errors when trying to restore
  #https://github.com/NixOS/nixpkgs/blob/nixos-25.05/nixos/modules/services/web-apps/immich.nix
  #services.postgresql = {
  #  enable = true;
  #  #ensureDatabases = mkIf cfg.database.createDB [ cfg.database.name ];
  #  #ensureUsers = mkIf cfg.database.createDB [
  #  #  {
  #  #    name = cfg.database.user;
  #  #    ensureDBOwnership = true;
  #  #    ensureClauses.login = true;
  #  #  }
  #  #];
  #  extensions = ps: with ps; [ pgvecto-rs ];
  #  settings = {
  #    shared_preload_libraries = [ "vectors.so" ];
  #    search_path = "\"$user\", public, vectors";
  #  };
  #};

  #services.nginx = {
  #  enable = true;
  #  virtualHosts."ptolemy.neon-chameleon.ts.net" = {
  #    locations."/inventree/" = {
  #      return = "301 $scheme://$host:1337$request_uri";
  #    };
  #    # enableACME = true;
  #    # forceSSL = true;
  #  };
  #};

  services.netdata = {
    enable = true;
    package = pkgs.netdataCloud;
    config = {
      global = {
        # uncomment to reduce memory to 32 MB
        #"page cache size" = 32;

        # update interval
        "update every" = 1;
      };
      web = {
        "default port" = ports.netdata;
      };
      ml = {
        # enable machine learning
        "enabled" = "yes";
      };
      plugins = {
        "python.d" = "yes";
      };
    };
    configDir = {
      "python.d/smartd_log.conf" = pkgs.writeText "smartd_log.conf" ''
        log_path: '/var/log/smartd/'
      '';
    };
    python.enable = true;
  };

  services.gitea = {
    enable = true;
    appName = "Gigahawk's Gitea Server";
    stateDir = "/mnt/pool/gitea";
    lfs = {
      enable = true;
    };
    settings = {
      indexer = {
        # Workaround for putting stateDir on MergerFS
        # https://github.com/go-gitea/gitea/issues/11154#issuecomment-635559118
        ISSUE_INDEXER_PATH = "/mnt/pool/gitea/data/indexers/issues.bleve";
        ISSUE_INDEXER_TYPE = "db";
      };
      server = {
        HTTP_PORT = ports.netdata;
        ROOT_URL = "http://ptolemy";
      };
    };
  };

  services.declarative-jellyfin = {
    serverId = "dfed9c03845d44d8bb2c74f7984d7761";

    network = {
      internalHttpPort = ports.jellyfin;
    };

    # Putting datadir in pool causes files to be owned by root for some
    # reason
    #dataDir = "/mnt/pool/jellyfin";
    #backupDir = "/mnt/pool/jellyfin/backups";

    libraries = {
      Movies = {
        enabled = true;
        contentType = "movies";
        pathInfos = [
          "/mnt/pool/Movies"
        ];
      };
      Shows = {
        enabled = true;
        contentType = "tvshows";
        pathInfos = [
          "/mnt/pool/Shows"
        ];
      };
      Music = {
        enabled = true;
        contentType = "music";
        pathInfos = [
          "/mnt/pool/Music"
        ];
      };
    };

    encoding = {
      enableHardwareEncoding = true;
      hardwareAccelerationType = "vaapi";
      enableDecodingColorDepth10Hevc = true;
      allowHevcEncoding = true;
      allowAv1Encoding = true;
      hardwareDecodingCodecs = [
        "mpeg2video"
        "h264"
        "hevc"
        "vp9"
        #"vc1"
        "av1"
      ];
    };
  };

  services.paperless = {
    enable = true;
    address = "0.0.0.0";
    # TODO: this apparently needs to be set but we don't
    # have a real domain, is hostname good enough?
    domain = "ptolemy";
    port = ports.paperless;
    dataDir = "/mnt/pool/paperless";
    passwordFile = config.age.secrets.paperless.path;
    consumptionDirIsPublic = true;
    configureTika = true;
    settings = {
      PAPERLESS_OCR_LANGUAGE = "eng";
      PAPERLESS_OCR_USER_ARGS = {
        deskew = true;
        optimize = 1;
        pdfa_image_compression = "lossless";
      };
    };
  };
  # Enabled by services.paperless.configureTika = true,
  # Explicitly define/set the default port to avoid conflicts
  services.gotenberg = {
    port = ports.gotenberg;
  };

  services.dawarich = {
    enable = true;
    webPort = ports.dawarich;
    localDomain = "ptolemy";
    secretKeyBaseFile = config.age.secrets.dawarich.path;
    environment = {
      STORE_GEODATA = "true";
      # What does this do?
      # PHOTON_API_HOST =
      # PHOTON_API_USE_HTTPS = "true";
      ENABLE_TELEMETRY = "false";

      ALLOW_EMAIL_PASSWORD_REGISTRATION = "true";
    };

    extraEnvFiles = [
      # TODO: Create file with OIDC_CLIENT_SECRET

    ];
  };

  services.rewheel-web = {
    enable = true;
    port = ports.rewheel;
    extraOptions = {
      log-level = "debug";
    };
  };

  power.ups = {
    enable = true;
    ups."apc-back-ups" = {
      driver = "usbhid-ups";
      port = "auto";
      directives = [
        "ignorelb"
        "override.battery.charge.warning = 90"
        "override.battery.charge.low = 80"
        "override.battery.runtime.low = 600"
      ];
    };
    users = {
      upsmon = {
        passwordFile = config.age.secrets.upsmon.path;
        upsmon = "primary";
      };
      jasper = {
        passwordFile = config.age.secrets.upsmon.path;
        actions = [
          "set"
          "fsd"
        ];
        instcmds = [ "all" ];
      };
    };
    upsmon.monitor."apc-back-ups".user = "upsmon";
    upsmon.settings = {
      MINSUPPLIES = 1;
      NOTIFYCMD = "${pkgs.writers.writeBash "upsmon-notify" ''
        NL=$'\n'
        full_message="UPS EVENT TYPE $NOTIFYTYPE FROM $UPSNAME ''${NL}''${NL}$1"
        ${
          (import ../../modules/xmpp-bridge/xmpp-alert.nix {
            inherit
              pkgs
              config
              inputs
              ;
          })
        }/bin/xmpp-alert echo "$full_message"
      ''}";
      POWERDOWNFLAG = "/run/killpower";
      RUN_AS_USER = "root";
      SHUTDOWNCMD = "${pkgs.systemd}/bin/shutdown now";
      NOTIFYFLAG = [
        [
          "ONLINE"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "ONBATT"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "LOWBATT"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "FSD"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "COMMOK"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "COMMBAD"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "SHUTDOWN"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "REPLBATT"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "NOCOMM"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "NOPARENT"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "CAL"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "NOTCAL"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "OFF"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "NOTOFF"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "BYPASS"
          "SYSLOG+WALL+EXEC"
        ]
        [
          "NOTBYPASS"
          "SYSLOG+WALL+EXEC"
        ]
        # Apparently these are invalid notify types?
        # Need to update to 2.8.3+
        # [ "ECO" "SYSLOG+WALL+EXEC" ]
        # [ "NOTECO" "SYSLOG+WALL+EXEC" ]
        # [ "ALARM" "SYSLOG+WALL+EXEC" ]
        # [ "NOTALARM" "SYSLOG+WALL+EXEC" ]
        # [ "OVER" "SYSLOG+WALL+EXEC" ]
        # [ "NOTOVER" "SYSLOG+WALL+EXEC" ]
        # [ "TRIM" "SYSLOG+WALL+EXEC" ]
        # [ "NOTTRIM" "SYSLOG+WALL+EXEC" ]
        # [ "BOOST" "SYSLOG+WALL+EXEC" ]
        # [ "NOTBOOST" "SYSLOG+WALL+EXEC" ]
        # [ "OTHER" "SYSLOG+WALL+EXEC" ]
        # [ "NOTOTHER" "SYSLOG+WALL+EXEC" ]
        # [ "SUSPEND_STARTING" "SYSLOG+WALL+EXEC" ]
        # [ "SUSPEND_FINISHED" "SYSLOG+WALL+EXEC" ]
      ];
    };
  };

  services.llama-cpp = {
    enable = true;
    package = pkgs.llama-cpp-vulkan;
    openFirewall = true;
    settings = {
      host = "0.0.0.0";
      port = ports.llama-cpp;

      # check the exact repo/quant on Hugging Face
      hf-repo = "unsloth/Qwen4-35B-A3B-GGUF:Q4_K_M";
      alias = "qwen";

      ctx-size = 32768;
      parallel = 1;
      fit = "on";
      flash-attn = "on";
      cache-type-k = "q8_0";
      cache-type-v = "q8_0";
      jinja = true;

      #api-key-file = "/run/credentials/llama-cpp.service/api-key";
    };
  };

  systemd.services.llama-cpp = {
    #serviceConfig.LoadCredential = "api-key:/etc/secrets/llama-key";
    environment = {
      XDG_CACHE_HOME = "/var/cache/llama-cpp";
      MESA_SHADER_CACHE_DIR = "/var/cache/llama-cpp";
    };
  };

  age.secrets = {
    #alert-outlook = {
    #  file = ../../secrets/alert-outlook.age;
    #};
    jasper = {
      file = ../../secrets/jasper-ptolemy.age;
    };
    #samba-virtualbox = {
    #  file = ../../secrets/samba-virtualbox.age;
    #  path = "/home/jasper/samba-test";
    #  mode = "777";
    #};
    syncthing-key = {
      file = ../../secrets/syncthing-key-ptolemy.age;
    };
    syncthing-cert = {
      file = ../../secrets/syncthing-cert-ptolemy.age;
    };
    tailscale-key = {
      file = ../../secrets/tailscale-ptolemy.age;
    };
    upsmon = {
      file = ../../secrets/upsmon-ptolemy.age;
    };
    xmpp-password = {
      file = ../../secrets/xmpp-password-ptolemy.age;
      group = "xmpp-alert";
      mode = "440";
    };
    xmpp-jid = {
      file = ../../secrets/xmpp-jid-ptolemy.age;
      group = "xmpp-alert";
      mode = "440";
    };
    xmpp-target-jid = {
      file = ../../secrets/xmpp-target-jid.age;
      group = "xmpp-alert";
      mode = "440";
    };
    inventree-secret = {
      file = ../../secrets/inventree-secret-ptolemy.age;
      owner = "inventree";
      group = "inventree";
    };
    inventree-backup-pat = {
      file = ../../secrets/inventree-backup-pat-ptolemy.age;
      owner = "inventree";
      group = "inventree";
    };
    inventree-jasper = {
      file = ../../secrets/inventree-jasper-ptolemy.age;
      owner = "inventree";
      group = "inventree";
    };
    restic-environment-storj = {
      file = ../../secrets/restic-environment-storj-ptolemy.age;
    };
    restic-repository-storj = {
      file = ../../secrets/restic-repository-storj-ptolemy.age;
    };
    restic-password-storj = {
      file = ../../secrets/restic-password-storj-ptolemy.age;
    };
    jellyfin-password = {
      file = ../../secrets/jellyfin-ptolemy.age;
      owner = "jellyfin";
      group = "jellyfin";
    };
    samba-password = {
      file = ../../secrets/samba-ptolemy.age;
    };
    paperless = {
      file = ../../secrets/paperless-ptolemy.age;
    };
    dawarich = {
      file = ../../secrets/dawarich-secret-key-base-ptolemy.age;
    };
    nix-serve-private-key = {
      file = ../../secrets/nix-serve-private-key-ptolemy.age;
    };
    wifi-env = {
      file = ../../secrets/wifi-env.age;
    };
  };
}
