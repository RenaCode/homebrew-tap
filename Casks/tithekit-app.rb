# TitheKit menu bar app cask template. The `tap` job of .github/workflows/release.yml renders it with
# scripts/render-tap.sh (version and sha256 from TitheKit-<version>.zip.sha256) and pushes the result to
# RenaCode/homebrew-tap as Casks/tithekit-app.rb. Edit THIS file: the next release overwrites the copy in the tap.
cask "tithekit-app" do
  version "0.5.0"
  sha256 "611d55ca755fb0266770ae7b5bda904d5b2f7022b6abfe2309366433a8cbc27c"

  url "https://github.com/RenaCode/tithekit-releases/releases/download/v#{version}/TitheKit-#{version}.zip"
  name "TitheKit"
  desc "Menu bar app for the TitheKit resource budget"
  homepage "https://tithekit.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  # The app talks to the tithekit daemon; its version must match the formula's.
  depends_on arch: :arm64
  depends_on formula: "tithekit"
  depends_on macos: :sequoia

  app "TitheKit.app"

  # Homebrew quits the app for an upgrade; the formula's daemon and the runner are not touched. Nothing keeps the app
  # alive (no LaunchAgent), so start it again after an install or upgrade.
  # (The older block form of this stanza is deprecated in Homebrew: "Use postflight_steps instead".)
  postflight_steps do
    run "/usr/bin/open", args: ["-g", "-a", "{{appdir}}/TitheKit.app"],
                         must_succeed: false, print_stderr: false
  end

  uninstall quit: "com.renacode.tithekit"

  zap trash: "~/Library/Preferences/com.renacode.tithekit.plist"

  caveats <<~EOS
    To start TitheKit at login, switch on "Open at login" in its menu bar menu. It is off until you do. (This uses the
    system's own login item; no LaunchAgent is needed. Keep the app in /Applications, where the cask puts it.)
    The CLI and the daemon come from the formula: `brew install renacode/tap/tithekit`.
  EOS
end
