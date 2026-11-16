# frozen_string_literal: true

require_relative "../lib/github_private_download"

class Mergers < Formula
  desc "CLI/TUI tool for Azure DevOps pull request merging via cherry-picking"
  homepage "https://github.com/egeapak/mergers"
  # Linux x86_64 is the default; macOS overrides it below.
  url "https://github.com/egeapak/mergers/releases/download/v1.3.0/mergers-x86_64-unknown-linux-gnu.tar.gz",
      using: GitHubPrivateDownload
  sha256 "f6a8e7414119aa890e39f3215ea256c62442bd094caf55c472e4adb5da5d617e"
  license "MIT"

  depends_on "git"

  on_macos do
    on_arm do
      url "https://github.com/egeapak/mergers/releases/download/v1.3.0/mergers-aarch64-apple-darwin.tar.gz",
          using: GitHubPrivateDownload
      sha256 "dce13b653cd4e2d8eb162125ba73c560eac022d38a1b0c6f7d222ebc218bb7fc"
    end

    on_intel do
      url "https://github.com/egeapak/mergers/releases/download/v1.3.0/mergers-x86_64-apple-darwin.tar.gz",
          using: GitHubPrivateDownload
      sha256 "8d8dd0d7f5ac503f47213a43389f4ca71ba3a44cd0b7d5c1c198acabb7f3d60d"
    end
  end

  # No arm64 Linux build: refuse to install there instead of having no URL.
  on_linux do
    depends_on arch: :x86_64
  end

  def install
    bin.install "mergers"

    # Ad-hoc re-sign to avoid macOS Gatekeeper blocking the binary
    return unless OS.mac?

    system "codesign", "--remove-signature", "#{bin}/mergers"
    system "codesign", "--force", "--sign", "-", "#{bin}/mergers"
  end

  def caveats
    <<~EOS
      This formula downloads from a private GitHub repository.
      Authentication is resolved automatically via `gh auth login`.
      If gh is not installed, set HOMEBREW_GITHUB_API_TOKEN instead.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mergers --version")
  end
end
