class Prbar < Formula
  desc "Menu bar app for your open GitHub PRs and the AI agents working on them"
  homepage "https://github.com/emilskovmand/prbar"
  url "https://github.com/emilskovmand/prbar/archive/refs/tags/v0.1.47.tar.gz"
  sha256 "f0ec602914e3b85d0206785b56db444387c3394fb50949e7b9e1abcdb89f95ed"
  head "https://github.com/emilskovmand/prbar.git", branch: "main"

  depends_on "gh"
  depends_on macos: :sequoia

  def install
    # Built from source: a locally built, ad-hoc signed app isn't quarantined, so Gatekeeper lets it run.
    system "swift", "build", "--disable-sandbox", "-c", "release"

    app = prefix/"PRBar.app"
    (app/"Contents/MacOS").mkpath
    cp ".build/release/PRBar", app/"Contents/MacOS/PRBar"
    cp "Resources/Info.plist", app/"Contents/Info.plist"
    # PRBar compares this against the newest release tag to offer in-app updates.
    system "/usr/libexec/PlistBuddy", "-c", "Set :CFBundleShortVersionString #{version}", app/"Contents/Info.plist"
    # Required to match only the bundle id, so macOS keeps PRBar's Accessibility and Automation
    # permissions across updates instead of tying them to one build's hash.
    system "codesign", "--force", "--sign", "-", "-r=designated => identifier \"dk.blissbudget.prbar\"", app

    # `prbar --dump` prints what the panel would show.
    bin.install_symlink app/"Contents/MacOS/PRBar" => "prbar"
  end

  service do
    run [opt_prefix/"PRBar.app/Contents/MacOS/PRBar"]
    keep_alive crashed: true
    process_type :interactive
  end

  def caveats
    <<~EOS
      Start PRBar now and at every login:
        brew services start prbar

      Or open it once without the service:
        open #{opt_prefix}/PRBar.app

      Once it has run, you can also open it by searching for PRBar in Spotlight.

      PRBar reads your open PRs with the GitHub CLI, so make sure it's logged in:
        gh auth login
    EOS
  end

  test do
    assert_predicate prefix/"PRBar.app/Contents/MacOS/PRBar", :executable?
  end
end
