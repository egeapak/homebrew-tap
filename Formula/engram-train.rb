# frozen_string_literal: true

class EngramTrain < Formula
  desc "Local LoRA fine-tuning for EngramDB models (engramdb train)"
  homepage "https://github.com/egeapak/engramdb"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.1/engram-train-aarch64-apple-darwin.tar.gz"
      sha256 "a437d66d3c777adfcddc8d184ed0e4eacf59d936f89af81d878c9fa0256d11fb"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.1/engram-train-x86_64-apple-darwin.tar.gz"
      sha256 "fd0d0114146ffaa64cc549ec1da0abb879bf3a73e8afe128f0ab3d24195be98a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.1/engram-train-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "3b548637fe2c7a4d559c14bc6a61ba3c1430ac49fbe4b1366b6e9b1d34def1e3"
    end
    on_intel do
      url "https://github.com/egeapak/engramdb/releases/download/v0.12.1/engram-train-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a252770712fd095f3b744d07df3bb825c4860993fec63a61ecb5824460711f4c"
    end
  end

  depends_on "engramdb"

  def install
    bin.install "engram-train"
    # Ad-hoc signature: an arm64 Mac does not start an unsigned binary.
    system "codesign", "--force", "--sign", "-", bin/"engram-train" if OS.mac?
  end

  def caveats
    <<~EOS
      Run it as `engramdb train`, for example:  engramdb train status

      Training needs a base model in the .engw format. No release ships one yet:
      make it from a checkout of the repository with `cargo xtask engw`.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/engram-train --version")
    # Pin the lookup to this formula, so that a copy on PATH cannot pass the test.
    ENV["ENGRAM_TRAIN_BIN"] = bin/"engram-train"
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
    engramdb = formula_opt_bin("engramdb")/"engramdb"
    system engramdb, "train", "status"
    system engramdb, "train", "prepare", "--source", testpath/"src", "--out", testpath/"data"
    assert_path_exists testpath/"data/train.jsonl"
  end
end
