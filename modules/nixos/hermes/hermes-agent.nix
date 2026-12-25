{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    inputs.hermes-agent.nixosModules.default
    ./cua-driver.nix
  ];

  options.my_config.hermes-agent = {
    enable = lib.mkEnableOption "hermes-agent";
    restic.enable = lib.mkEnableOption "hermes-agent restic 备份" // {
      default = true;
    };
  };

  config = lib.mkIf config.my_config.hermes-agent.enable {

    sops.secrets.telegram_bot_token = { };
    sops.secrets.telegram_user_id = { };
    sops.secrets.qq_bot_app_id = { };
    sops.secrets.qq_bot_client_secret = { };
    sops.secrets.qq_bot_allowed_user = { };
    sops.secrets.qq_bot_home_channel = { };
    sops.secrets.hermes-email-address = { };
    sops.secrets.hermes-email-password = { };
    sops.secrets.hermes-email-home-address = { };
    sops.secrets.feishu_appid = { };
    sops.secrets.feishu_app_secret = { };
    sops.secrets.feishu_allowed_users = { };
    sops.secrets.feishu_home_channel = { };
    sops.secrets.fal_api_key = { };
    sops.secrets.hermes_api_server_key = { };
    sops.secrets.hermes_a2a_peer_tokens = { };
    sops.secrets.gn_a2a_tokens = { };
    sops.secrets.miku_a2a_tokens = { };
    sops.secrets.hermes_dashboard_password_hash = { };
    sops.secrets.hermes_dashboard_secret = { };

    sops.templates."hermes-env" =
      let
        hermes-env = {
          OPENAI_API_KEY = config.sops.placeholder.new_api_key;

          # Telegram
          TELEGRAM_BOT_TOKEN = config.sops.placeholder.telegram_bot_token;
          TELEGRAM_ALLOWED_USERS = config.sops.placeholder.telegram_user_id;
          TELEGRAM_HOME_CHANNEL = config.sops.placeholder.telegram_user_id;

          # QQ
          QQ_APP_ID = config.sops.placeholder.qq_bot_app_id;
          QQ_CLIENT_SECRET = config.sops.placeholder.qq_bot_client_secret;
          QQ_ALLOWED_USERS = config.sops.placeholder.qq_bot_allowed_user;
          QQBOT_HOME_CHANNEL = config.sops.placeholder.qq_bot_home_channel;

          # Email
          EMAIL_ADDRESS = config.sops.placeholder.hermes-email-address;
          EMAIL_PASSWORD = config.sops.placeholder.hermes-email-password;
          EMAIL_IMAP_HOST = "imap.feccc.site";
          EMAIL_SMTP_HOST = "smtp.feccc.site";

          #FeiShu
          FEISHU_CONNECTION_MODE = "websocket";
          FEISHU_DOMAIN = "feishu";
          FEISHU_APP_ID = config.sops.placeholder.feishu_appid;
          FEISHU_APP_SECRET = config.sops.placeholder.feishu_app_secret;
          FEISHU_ALLOWED_USERS = config.sops.placeholder.feishu_allowed_users;
          FEISHU_HOME_CHANNEL = config.sops.placeholder.feishu_home_channel;

          # Security (recommended)
          EMAIL_ALLOWED_USERS = config.sops.placeholder.hermes-email-home-address;

          # Optional — Seconds between inbox checks (default: 15)
          EMAIL_IMAP_PORT = 993;
          EMAIL_SMTP_PORT = 465;
          EMAIL_POLL_INTERVAL = 15;
          EMAIL_HOME_ADDRESS = config.sops.placeholder.hermes-email-home-address;

          # Image gen
          FAL_KEY = config.sops.placeholder.fal_api_key;

          HERMES_MEDIA_ALLOW_DIRS = "/data:/home/hermes:/tmp";

          # API SERVER
          API_SERVER_ENABLED = "true";
          API_SERVER_HOST = "0.0.0.0";
          API_SERVER_PORT = "8642";
          API_SERVER_KEY = config.sops.placeholder.hermes_api_server_key;

          # A2A (Agent-to-Agent)
          # 安全机制：配了 token 才真正绑定 0.0.0.0，否则插件自动回落 127.0.0.1
          A2A_PORT = "9900";
          A2A_AGENT_NAME = "Kaguya";
          A2A_HOST = "0.0.0.0";
          A2A_PEER_TOKENS = config.sops.placeholder.hermes_a2a_peer_tokens;
          A2A_ALLOW_ALL_USERS = "true";

          # Signal
          SIGNAL_HTTP_URL = "http://${config.networking.hostName}.local:8116";
          SIGNAL_ACCOUNT = config.sops.placeholder.signal-account;
          SIGNAL_ALLOWED_USERS = config.sops.placeholder.signal-account;
          SIGNAL_HOME_CHANNEL = config.sops.placeholder.signal-account;
        };
      in
      {
        content = lib.generators.toKeyValue { } hermes-env;
      };

    networking.firewall.allowedTCPPorts = [
      8642 # API SERVER
      9900 # A2A 开放端口
      9120 # Webapp
    ];

    sops.secrets.new_api_key = { };
    sops.secrets.new_api_base_url_for_openai = { };

    # 使用 sops template 生成配置文件，通过 configFile 注入
    # 避免在 settings 中写入 base_url，防止明文存储
    sops.templates."hermes-agent-config" =
      let
        # 从 hermes-agent 源码读当前 schema 版本
        hermesConfigVersion =
          let
            lines = lib.splitString "\n" (
              builtins.readFile "${inputs.hermes-agent.outPath}/hermes_cli/config_defaults.py"
            );
            line = lib.findFirst (l: lib.hasInfix "\"_config_version\"" l) "" lines;
          in
          lib.toInt (builtins.head (builtins.match ".*\"_config_version\": *([0-9]+).*" line));

        hermes-config = {
          timezone = "Asia/Shanghai";

          _config_version = hermesConfigVersion;

          webapp = {
            enabled = true;
            host = "::";
            port = 9120;
          };
          display = {
            language = "zh";
            busy_input_mode = "interrupt"; # 新传入的消息中断当前操作并立即被处理
          };
          stt = {
            provider = "local";
            language = "zh";
            local = {
              model = "small";
              language = "zh";
              initial_prompt = "简体中文， English";
            };
          };
          telemetry.shared_metrics = {
            enabled = false;
            send = false;
            offer_version = 2;
          };
          dashboard.basic_auth = {
            username = "miku";
            password_hash = config.sops.placeholder.hermes_dashboard_password_hash;
            secret = config.sops.placeholder.hermes_dashboard_secret;
          };
          compression.prepare_ahead = true;
          sessions = {
            auto_prune = true;
            retention_days = 90;
          };
          plugins.auto_apply = true;
          delegation.prefix_stagger_seconds = 2;

          model = {
            provider = "new-api";
            default = "mimo-v2.6-flash";
          };
          fallback_model = {
            base_url = config.sops.placeholder.new_api_base_url_for_openai;
            provider = "custom";
            key_env = "OPENAI_API_KEY";
            model = "deepseek-flash";
            context_length = 1048576;
            max_tokens = 384000;
            supports_vision = true;
          };
          auxiliary = {
            compression = {
              provider = "new-api";
              model = "deepseek-flash";
            };
            approval = {
              provider = "new-api";
              model = "deepseek-flash";
            };
          };
          providers = {
            "new-api" = {
              base_url = config.sops.placeholder.new_api_base_url_for_openai;
              key_env = "OPENAI_API_KEY";
              models = {
                "gemini-3.1-pro-preview" = {
                  context_length = 1048576;
                };
                "deepseek-flash" = {
                  context_length = 1048576;
                  max_tokens = 384000;
                  supports_vision = true;
                };
                "kimi-k3" = {
                  context_length = 1048576;
                };
                "glm-5.3-flash" = {
                  context_length = 1000000;
                  max_tokens = 131071;
                  supports_vision = true;
                };
                "mimo-v2.6-pro" = {
                  context_length = 1048576;
                  max_tokens = 131072;
                  supports_vision = true;
                };
                "mimo-v2.6-flash" = {
                  context_length = 1048576;
                  max_tokens = 131072;
                  supports_vision = true;
                };
              };
            };
          };
          moa = {
            default_preset = "default";
            presets = {
              default = {
                reference_models = [
                  {
                    provider = "new-api";
                    model = "deepseek-flash";
                  }
                  {
                    provider = "new-api";
                    model = "mimo-v2.6-pro";
                  }
                  {
                    provider = "new-api";
                    model = "kimi-k3";
                  }
                  {
                    provider = "new-api";
                    model = "google/gemini-4-argon";
                  }
                ];
                aggregator = {
                  provider = "new-api";
                  model = "deepseek-flash";
                };
                max_tokens = 384000;
                fanout = "per_iteration";
                enabled = true;
              };
            };
          };
          image_gen.model = "fal-ai/gpt-image-2";
          memory = {
            provider = "hindsight";
            user_profile_enabled = true;
            memory_enabled = true;
          };
          agent = {
            reasoning_overrides = {
              "deepseek-flash" = "max";
            };
            tool_use_enforcement = false;
            task_completion_guidance = false;
            execution_guidance = false;
          };
          approvals = {
            mode = "smart";
            destructive_slash_confirm = false; # /clear, /new, /reset, /undo 不再弹出确认
          };
          # A2A 出站工具：a2a 在默认关闭清单中，需按平台显式启用
          platform_toolsets = {
            cli = [
              "hermes-cli"
              "a2a"
            ];
            qqbot = [
              "hermes-qqbot"
              "a2a"
            ];
            telegram = [
              "hermes-telegram"
              "a2a"
            ];
            feishu = [
              "hermes-feishu"
              "a2a"
            ];
            email = [
              "hermes-email"
              "a2a"
            ];
            signal = [
              "hermes-signal"
              "a2a"
            ];
            webhook = [
              "hermes-webhook"
              "a2a"
            ];
            api_server = [
              "hermes-api-server"
              "a2a"
            ];
            cron = [
              "hermes-cron"
              "a2a"
            ];
          };
          # A2A 出站对端
          a2a_agents = {
            gn-agent = {
              url = "http://[201:397a:cb96:f2a5:df5f:2a23:6ab7:ad52]:9900";
              auth = {
                type = "bearer";
                token = config.sops.placeholder.gn_a2a_tokens;
              };
            };
            miku-agent = {
              url = "http://miku.local:9900";
              auth = {
                type = "bearer";
                token = config.sops.placeholder.miku_a2a_tokens;
              };
            };
          };
          terminal.cwd = "/data/workspace";
          # vault 登录项后端
          vault.bitwarden = {
            enabled = true;
            binary_path = "${pkgs.bitwarden-cli}/bin/bw";
          };
          mcp_servers = {
            "codebase-memory-mcp" = {
              command = "${
                inputs.codebase-memory-mcp.packages.${pkgs.stdenv.hostPlatform.system}.default
              }/bin/codebase-memory-mcp";
              env = {
                CBM_CACHE_DIR = "/tmp/codebase-memory-mcp";
              };
            };
          };
        };
      in
      {
        content = builtins.readFile ((pkgs.formats.yaml { }).generate "hermes-config.yaml" hermes-config);
      };

    # A2A 入站 IPv6 代理：a2a 插件（ThreadingHTTPServer）只绑 IPv4，
    # 用 v6-only 监听转发，使 Yggdrasil 等 IPv6 对端可达（与容器内 0.0.0.0:9900 同端口共存，v4/v6 地址族不冲突）
    systemd.services.a2a-ipv6-proxy = {
      description = "A2A IPv6 to IPv4 forward";
      after = [
        "network.target"
        "hermes-agent.service"
      ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.socat}/bin/socat TCP6-LISTEN:9900,ipv6only=1,fork,reuseaddr TCP4:127.0.0.1:9900";
        Restart = "always";
        RestartSec = "5";
      };
    };

    # Hermes Agent 服务配置
    services.hermes-agent = {
      enable = true;

      # 使用容器模式
      container = {
        enable = true;
        # /tmp 用 tmpfs
        extraOptions = [
          "--tmpfs"
          "/tmp:rw,size=1g"
        ];
      };

      environmentFiles = [ config.sops.templates."hermes-env".path ];

      # 通过 configFile 指定 sops 模板生成的配置文件
      # 这样 base_url 不会以明文形式出现在 /nix/store
      configFile = config.sops.templates."hermes-agent-config".path;

      # 将 hermes CLI 添加到系统 PATH，并全局设置 HERMES_HOME
      addToSystemPackages = true;

      # codebase-memory-mcp — 代码库知识图谱 MCP server
      # bitwarden-cli (bw) — Hermes vault 的 Bitwarden 登录项后端
      extraPackages = [
        inputs.codebase-memory-mcp.packages.${pkgs.stdenv.hostPlatform.system}.default
        pkgs.bitwarden-cli
      ];

      extraDependencyGroups = [
        "fal" # 图片生成
        "messaging"
        "feishu"
      ];
    };

    # hermes 所需 Hindsight 连接配置（供 activationScripts 复制到hermes目录内实文件）
    sops.templates."hindsight-hermes-config" = {
      content = builtins.toJSON {
        mode = "local_external";
        api_url = "http://${config.networking.hostName}.local:8114";
        recall_budget = "mid";
        memory_mode = "hybrid";
        auto_retain = true;
        auto_recall = true;
      };
      mode = "0600";
    };

    # 将 Hindsight 连接配置复制到容器内可达路径
    system.activationScripts."hermes-hindsight-config" = {
      text = ''
        DIR=${config.services.hermes-agent.stateDir}/.hermes/hindsight
        mkdir -p "$DIR"
        cp -L ${config.sops.templates."hindsight-hermes-config".path} "$DIR/config.json"
        chown ${config.services.hermes-agent.user}:${config.services.hermes-agent.group} "$DIR/config.json"
        chmod 600 "$DIR/config.json"
      '';
      deps = [
        "setupSecrets"
        "hermes-agent-setup"
      ];
    };

    # bw CLI：Hermes 走 config.yaml 的 vault.bitwarden.binary_path 绝对路径；
    # /data/bin/bw 软链给用户 docker exec 手动登录用（bw 数据默认写 ~/.config，home 卷已持久化）
    system.activationScripts."hermes-bitwarden-cli-dir" = {
      text = ''
        mkdir -p ${config.services.hermes-agent.stateDir}/bin
        ln -sfn ${pkgs.bitwarden-cli}/bin/bw ${config.services.hermes-agent.stateDir}/bin/bw
      '';
      deps = [ "hermes-agent-setup" ];
    };

    # 权限取 2750：组内成员可读、可进，不能写。
    # Hermes 只在控制目录不可被同组用户写入时才接受它。
    # stateDir 同时是 hermes 的家目录，组可写会让 sshd StrictModes 拒绝登录。
    # tmpfiles 对同一路径只认第一条，mkBefore 让它排在 2770 之前。
    systemd.tmpfiles.rules = lib.mkBefore (
      map
        (p: "d ${p} 2750 ${config.services.hermes-agent.user} ${config.services.hermes-agent.group} - -")
        [
          config.services.hermes-agent.stateDir
          "${config.services.hermes-agent.stateDir}/.hermes"
        ]
    );

    sops.secrets.hermes-agent-restic-backup-password = { };
    # restic 备份
    services.restic.backups = lib.mkIf config.my_config.hermes-agent.restic.enable {
      hermes-agent-bak = {
        initialize = true;
        passwordFile = config.sops.secrets.hermes-agent-restic-backup-password.path;
        paths = [
          config.services.hermes-agent.stateDir
        ];
        exclude = [
          "current-entrypoint"
          "current-package"
          ".env"
          ".gc-root"
          ".gc-root-entrypoint"
        ];
        repository = "sftp:miku@truenas.local:/mnt/NAS/share/Backup/hermes-agent/${config.networking.hostName}";
        extraBackupArgs = [
          "--pack-size 128" # 最大128MB
        ];
        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
          RandomizedDelaySec = "5h";
        };
        pruneOpts = [
          "--keep-daily 7"
          "--keep-weekly 5"
          "--keep-monthly 12"
          "--keep-yearly 5"
          "--max-unused 10%"
        ];
      };
    };

    users.users.miku.extraGroups = [ config.services.hermes-agent.group ];
  };
}
