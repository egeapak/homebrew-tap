# frozen_string_literal: true

class Engramdb < Formula
  desc "Project-scoped persistent memory store for coding agents"
  homepage "https://github.com/egeapak/engramdb"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v0.13.0/engramdb-aarch64-apple-darwin.tar.gz"
      sha256 "d8150d2797661a2094b1c3f8c2b609816a2f092b1e2e01c09022f7c0b3dd7e2e"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v0.13.0/engramdb-x86_64-apple-darwin.tar.gz"
      sha256 "6de64aa940cd3b69b755f5a4a8c3e4205079f5ac60e0d6da609ee0a048102f00"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v0.13.0/engramdb-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "3bba28ea537819233b459c6ba583bf2a9218219d31ab4e9375f84ddab0f1246b"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v0.13.0/engramdb-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c58386ea6225720a0b41906ded336149cabbee5174258ca71793bd54cc27ad32"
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
