# frozen_string_literal: true

class EngramTrain < Formula
  desc "Local LoRA fine-tuning for EngramDB models (engramdb train)"
  homepage "https://github.com/egeapak/engramdb"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v0.13.0/engram-train-aarch64-apple-darwin.tar.gz"
      sha256 "9a15f1370d4eebecac1487413d5d95794bf7b0f58b162816577d4d3f3270d768"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v0.13.0/engram-train-x86_64-apple-darwin.tar.gz"
      sha256 "858ecd5c0913626e555fc4716a8470807729c856aa107dee0e0ac5ace9422dd4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v0.13.0/engram-train-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "22f026f52a75891765ed8718e12c8cd52d026dd12385bc4b3c5964db8cc625d9"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v0.13.0/engram-train-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "6d84215c83fe657358c6198d9008829d9fb1c78bcadd2e79864d967c090347bc"
    end
  end

  def install
    bin.install "engram-train"
    # Ad-hoc signature: an arm64 Mac does not start an unsigned binary.
    system "codesign", "--force", "--sign", "-", bin/"engram-train" if OS.mac?
  end

  def caveats
    <<~EOS
      With engramdb installed, run it as `engramdb train`, for example:
        engramdb train status

      Training needs a base model in the .engw format. No release ships one yet:
      make it from a checkout of the repository with `cargo xtask engw`.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/engram-train --version")
    topics = %w[database deployment authentication logging caching testing]
    topics.each_with_index do |topic, i|
      (testpath/"src/#{topic}.md").write <<~EOS
        ---
        version: 2
        id: 019f0000-0000-7000-8000-00000000000#{i}
        type: decision
        status: Active
        title: How the project handles #{topic}
        ---

        # How the project handles #{topic}

        **Summary:** The #{topic} setup is documented here

        ## Content

        This note explains the choices that the team made about #{topic}.
      EOS
    end
    system bin/"engram-train", "status"
    system bin/"engram-train", "prepare", "--source", testpath/"src", "--out", testpath/"data"
    assert_path_exists testpath/"data/train.jsonl"
  end
end
