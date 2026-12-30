# frozen_string_literal: true

class Engramdb < Formula
  desc "Project-scoped persistent memory store for coding agents"
  homepage "https://github.com/egeapak/engramdb"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.1/engramdb-aarch64-apple-darwin.tar.gz"
      sha256 "3f842cc611f803568a3a157a53f52d027c28e11c1a1eb935a5498bed3fa6b9fb"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.1/engramdb-x86_64-apple-darwin.tar.gz"
      sha256 "cb308fb8a99e1aecfa457b824a678d6981133e1b247d3b61d3b6b95cbea57e6a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.1/engramdb-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "506998391e0231190d84373ab375592032eb1aa1359bc7aa79573a588d56e715"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.1/engramdb-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "62b649b92cdd15f2cfb2c069316bef98a2290401c7c163306d27da6e756767ad"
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
