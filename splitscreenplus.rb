cask "splitscreenplus" do
  version "1.0.0"
  sha256 "971bc133456c3f808fea34d5ddc7941326e015e1e4550f2f0d146a90e60a9475" # SHA256 of the compiled SplitScreenPlus.zip

  # Replace YOUR_GITHUB_USERNAME with your actual GitHub username
  url "https://github.com/YOUR_GITHUB_USERNAME/splitscreenplus/releases/download/v#{version}/SplitScreenPlus.zip"
  name "SplitScreenPlus"
  desc "Ultra-lightweight native macOS window manager with dual monitor support"
  homepage "https://github.com/YOUR_GITHUB_USERNAME/splitscreenplus"

  app "SplitScreenPlus.app"

  zap trash: [
    "~/Library/Preferences/com.user.SplitScreenPlus.plist",
  ]
end
