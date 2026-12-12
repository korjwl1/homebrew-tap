cask "wireguide" do
  version "0.7.1"
  sha256 "f31ae512889889c3994faa2d5622b4eade5201530b30f162de35caef38b23c9d"

  url "https://github.com/korjwl1/wireguide/releases/download/v#{version}/WireGuide-darwin-arm64.zip"
  name "WireGuide"
  desc "Cross-platform WireGuard VPN desktop client"
  homepage "https://github.com/korjwl1/wireguide"

  depends_on arch: :arm64
  depends_on macos: :monterey

  app "WireGuide.app"

  # Symlink the CLI onto PATH (Homebrew's bin), so users get a
  # global `wireguide ctl ...` after `brew install` instead of
  # the in-bundle `/Applications/WireGuide.app/Contents/MacOS/wireguide`.
  binary "#{appdir}/WireGuide.app/Contents/MacOS/wireguide"

  # auto_updates true tells `brew upgrade` to defer to the
  # app's own update mechanism, which prevents brew + the
  # in-app scheduler from racing to upgrade the same install
  # (the wireguide RunUpdate path also shells out to brew, so
  # without this flag a user clicking "Update Now" while brew
  # is auto-upgrading hits a lock contention).
  auto_updates true

  # App updates handle their own restart after Homebrew has finished.
  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/WireGuide.app"]
  end

  uninstall quit: "com.korjwl1.wireguide"

  zap launchctl: "com.wireguide.helper",
      delete: [
        "/Library/PrivilegedHelperTools/com.wireguide.helper",
        "/Library/LaunchDaemons/com.wireguide.helper.plist",
        "/var/run/com.wireguide.helper.sock",
        "/Library/Application Support/wireguide/pf-was-enabled",
      ],
      trash: [
        "~/Library/Application Support/WireGuide",
        "~/Library/Preferences/com.korjwl1.wireguide.plist",
        "/var/run/wireguide",
        "/var/log/wireguide-helper.log",
        "/var/log/wireguide-helper.log.1",
        "/var/log/wireguide-helper.log.2",
        "/var/log/wireguide-helper.log.3",
        "/var/log/wireguide-helper.log.4",
        "/var/log/wireguide-helper.log.5",
        "/var/log/wireguide-helper.stderr.log",
      ]
end
