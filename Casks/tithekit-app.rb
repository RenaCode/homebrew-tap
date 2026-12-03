# TitheKit menu bar app cask template. The `tap` job of .github/workflows/release.yml renders it with
# scripts/render-tap.sh (version and sha256 from TitheKit-<version>.zip.sha256) and pushes the result to
# RenaCode/homebrew-tap as Casks/tithekit-app.rb. Edit THIS file: the next release overwrites the copy in the tap.
cask "tithekit-app" do
  version "0.3.1"
  sha256 "a013516da1db4074d5bccf8cc0447a5107c8c406b11af1f406e1095b77a80bcf"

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
