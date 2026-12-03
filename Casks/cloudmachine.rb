# Cask template. The `release.yml` workflow substitutes the version and sha256
# for the placeholders and pushes the result to RenaCode/homebrew-tap as
# Casks/cloudmachine.rb. Edit THIS file - the next release overwrites the copy
# in the tap.
cask "cloudmachine" do
  version "1.3.55"
  sha256 "b467009522dce6ea690314a0c74c79ff72e7e29f9aedabcbec6ae9eba9fa8537"

  # The source repository is private; the signed and notarized .dmg is
  # published to the public RenaCode/cloudmachine-releases by release.yml.
  url "https://github.com/RenaCode/cloudmachine-releases/releases/download/v#{version}/CloudMachine-#{version}.dmg"
  name "CloudMachine"
  desc "Time Machine backups to Google Drive"
  homepage "https://github.com/RenaCode/cloudmachine-releases"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sonoma

  app "CloudMachine.app"

  # The app is signed with a Developer ID and notarized, so Gatekeeper accepts
  # the downloaded copy as it is: no quarantine handling here.
  #
  # The agents DO need a reload after an upgrade: launchd refuses to start
  # them from the replaced bundle (spawn failed, OS_REASON_CODESIGNING) - seen
  # on the 1.3.0 -> 1.3.1 upgrade. The cask cannot do it (its steps run in the
  # Homebrew sandbox, without ~/Library/LaunchAgents), so the app does: Homebrew
  # quits it for the upgrade and reopens it, and on launch it reloads the
  # agents (`AgentRepair`). The backup watchdog repairs them too, every 30 min.

  # Deliberately WITHOUT `uninstall launchctl:` - Homebrew runs `uninstall`
  # directives on `brew upgrade` too, and the agents keep the machine and its
  # guard going across an upgrade. The agents are removed manually (caveats).
  uninstall quit: "com.renacode.cloudmachine"

  # Deliberately without ~/.cloudmachine and ~/.lima: the machine and its
  # upload buffer live there, i.e. backups not yet sent to Google Drive.
  zap trash: [
    "~/Library/Logs/CloudMachine",
    "~/Library/Preferences/com.renacode.cloudmachine.plist",
  ]

  caveats <<~EOS
    Open CloudMachine (`open -a CloudMachine`): its window lists the
    remaining setup steps for this Mac, with a button for each.

    The backup runs in a Lima machine: `brew install lima` first.

    `brew upgrade --cask renacode/tap/cloudmachine` keeps the machine
    running; the app reloads the background agents when it reopens.
    `cloudmachine-agent vm-status` shows "Agents: OK" once they run the
    new version.

    Uninstalling does NOT stop the launchd agents or delete the machine
    (its buffer may hold backups not yet sent to Google Drive).
    Before `brew uninstall`, run:
      cloudmachine-agent prepare-shutdown
    then `limactl delete cmsmb` and remove
    ~/Library/LaunchAgents/com.renacode.cloudmachine.*.plist.

    Full Disk Access is tied to the signing identity (Developer ID): grant it
    once and it survives upgrades. Moving from a locally built copy, or from a
    release signed before 1.3.55 (self-signed certificate), needs one re-grant.
  EOS
end
