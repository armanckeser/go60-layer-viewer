# Live-view firmware: both halves combined into go60.uf2.
{ firmware ? import ../src {} }:

let
  config = ./.;
  keymap = "${config}/go60.keymap";

  githubModule = { owner, repository, revision }:
    "${builtins.fetchTarball "https://github.com/${owner}/${repository}/archive/${revision}.tar.gz"}";

  rawHid = githubModule {
    owner = "zzeneg";
    repository = "zmk-raw-hid";
    revision = "6a37765dfab6197292e7a9f47305dcf87386d56a";
  };
  layerNotifier = githubModule {
    owner = "srwi";
    repository = "zmk-keypeek-layer-notifier";
    revision = "23a9e46287e083a66d1d6f1939f68efb1f0f5295";
  };

  left = firmware.zmk.override {
    board = "go60_lh";
    inherit keymap;
    kconfig = "${config}/go60.conf;${config}/live-view.conf";
    shield = "raw_hid_adapter";
    snippets = [ "studio-rpc-usb-uart" ];
    extraModules = [ rawHid layerNotifier ];
  };
  right = firmware.zmk.override {
    board = "go60_rh";
    inherit keymap;
    kconfig = "${config}/go60.conf";
  };

in firmware.combine_uf2 left right "go60"
