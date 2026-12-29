# frozen_string_literal: true

class Engramdb < Formula
  desc "Project-scoped persistent memory store for coding agents"
  homepage "https://github.com/egeapak/engramdb"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.0/engramdb-aarch64-apple-darwin.tar.gz"
      sha256 "0556fe1458154cc0c36b3ba1e399131edad2ab0483d8a25412cfee8f5e8e07a7"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.0/engramdb-x86_64-apple-darwin.tar.gz"
      sha256 "e6414fea428ee72c17ff0d41e2b645eb74716e3b6c48c076efdee6f3736f21d1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.0/engramdb-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "7173fd72472f25e0247149049eba4e544892b409cd7529b06630580372b47405"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.0/engramdb-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "af829b3d3324bb4f3876c033794bc6918405ed93e23cabc0bcda194d2738b8ee"
    end
  end

  def install
    bin.install "engramdb"
    # Ad-hoc signature: an arm64 Mac does not start an unsigned binary.
    system "codesign", "--force", "--sign", "-", bin/"engramdb" if OS.mac?
  end

  def caveats
    <<~EOS
      Set up Claude Code:      engramdb setup --global
      Start in a project:      engramdb init
      Check the installation:  engramdb doctor

      Coming from 0.10 or older? Open every project once with 0.11 first:
        brew install egeapak/tap/engramdb@0.11
        cd <project> && $(brew --prefix engramdb@0.11)/bin/engramdb doctor
        $(brew --prefix engramdb@0.11)/bin/engramdb doctor --global
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/engramdb --version")
    # No model is downloaded: the memory is stored without a vector.
    ENV["ENGRAMDB_OFFLINE"] = "1"
    ENV["ENGRAMDB_IN_PROCESS"] = "1"
    system bin/"engramdb", "init"
    system bin/"engramdb", "add", "-t", "decision", "-s", "Brewed", "-c", "Installed with Homebrew."
    assert_match "Brewed", shell_output("#{bin}/engramdb list")
  end
end
