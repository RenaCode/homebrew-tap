# Cask template. The `release.yml` workflow substitutes the version and sha256
# for the placeholders and pushes the result to RenaCode/homebrew-tap as
# Casks/cloudmachine.rb. Edit THIS file - the next release overwrites the copy
# in the tap.
cask "cloudmachine" do
  version "1.3.61"
  sha256 "79c3fd3751329ca0a3a7f29bb3933af5a94c5fcffba4d2a331d137ee4a7d8207"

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

  # Starts the NEW version after an install or upgrade. `-n` is needed: an old instance that
  # went to the background (a Quit with bands waiting for upload) is still running under the
  # same bundle id, and a plain open would only wake that old copy. The new instance asks the
  # old one to hand over; the old one leaves WITHOUT stopping the machine and the new one
  # adopts it. With no old instance running it simply starts. Best effort: if the step
  # cannot open the app, Homebrew's own reopen after `quit:` or the next login starts it.
  postflight_steps do
    run "/usr/bin/open", args: ["-n", "-b", "com.renacode.cloudmachine"], must_succeed: false
  end

  # Deliberately WITHOUT `uninstall launchctl:` - Homebrew runs `uninstall`
  # directives on `brew upgrade` too. The one agent starts the app at login;
  # `quit:` below closes the app, which stops the machine cleanly (and asks
  # first when a backup runs); with bands waiting for upload the app quits and
  # the machine keeps running; the new version adopts it. The agent is removed
  # manually (caveats).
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

    `brew upgrade --cask renacode/tap/cloudmachine` quits the app, which
    stops the machine cleanly (it asks first while a backup runs; with bands
    waiting for upload the app stays in the menu bar and closes by itself
    when the queue is empty, the machine keeps running), and starts the
    new version, which starts or adopts the machine; the old copy that is
    waiting to close leaves without stopping it.
    `cloudmachine-agent vm-status` shows "Agents: OK" once they run the
    new version.

    Uninstalling does NOT stop the launchd agent or delete the machine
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
