# TitheKit menu bar app cask template. The `tap` job of .github/workflows/release.yml renders it with
# scripts/render-tap.sh (version and sha256 from TitheKit-<version>.zip.sha256) and pushes the result to
# RenaCode/homebrew-tap as Casks/tithekit-app.rb. Edit THIS file: the next release overwrites the copy in the tap.
cask "tithekit-app" do
  version "0.3.0"
  sha256 "8b8aa80e3f4b15881c58763fd6a1d80e572a5434e686b488ed34ca3664e5c9a0"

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

  # Homebrew quits the app for an upgrade; the formula's daemon and the runner are not touched.
  uninstall quit: "com.renacode.tithekit"

  zap trash: "~/Library/Preferences/com.renacode.tithekit.plist"

  caveats <<~EOS
    Add TitheKit to System Settings > General > Login Items to start it at login.
    The CLI and the daemon come from the formula: `brew install tithekit`.
  EOS
end
