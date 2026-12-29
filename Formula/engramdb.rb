# frozen_string_literal: true

class Engramdb < Formula
  desc "Project-scoped persistent memory store for coding agents"
  homepage "https://github.com/egeapak/engramdb"
  version "0.11.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v#{version}/engramdb-aarch64-apple-darwin.tar.gz"
      sha256 "9392c9e8f451821045fee1515c874dc3ccb676ce2dff471f83cd3c3cb39d051c"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v#{version}/engramdb-x86_64-apple-darwin.tar.gz"
      sha256 "2d2f11be8d2d0998375b1310c7a1de1a9e37b2edbc95ad8c00e136612303676e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v#{version}/engramdb-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "976e5a5f301d781f58dc7b9ebe0be471a5a2de6af36d93dd6a4af92785840508"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v#{version}/engramdb-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "f95a8a1fa36623633718d6e35a290f3e5aa0e92eb78ffae24c7cd8bc615ace53"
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
