class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.7/memento-v0.4.7-aarch64-apple-darwin.tar.gz"
      sha256 "05f05957357d41c5f4dc424f8ae2bf8c37269a2097a87547ea7b950807ffb52b"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.7/memento-v0.4.7-x86_64-apple-darwin.tar.gz"
      sha256 "ec0cfe2d9bdf76152209122a72898e25802b15df688b8e8ce743849c089d46d2"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.7/memento-v0.4.7-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "40e7f60b53bb7269c0b3c25b3d0956936a9fccb7c8c4caa8d02ba893636965ce"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.7/memento-v0.4.7-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "4407883c8fa19b783b4614f8d681c27ed9ea890cfefc1f6954bd4d1fbec9a590"
    end
  end

  def install
    bin.install "memento", "mementod", "memento-mcp"
    libexec.install "tools"
    (libexec/"memento").install "scripts/install.sh"
    (pkgshare/"skills").install ".agents/skills/memento-runtime"
    (bin/"memento-vault-sync").write <<~SH
      #!/bin/bash
      export PYTHONPATH="#{libexec}${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{formula_opt_bin("python@3.12")}/python3.12" -m tools.vault_sync.cli "$@"
    SH
    (bin/"memento-agent-install").write <<~SH
      #!/bin/bash
      export MEMENTO_SKILL_SOURCE="#{pkgshare}/skills/memento-runtime"
      exec "#{libexec}/memento/install.sh" --program skip "$@"
    SH
  end

  service do
    run [opt_bin/"mementod", "--foreground"]
    keep_alive true
    process_type :background
    log_path var/"log/mementod.log"
    error_log_path var/"log/mementod.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/memento --version")
    assert_match version.to_s, shell_output("#{bin}/mementod --version")
    assert_match version.to_s, shell_output("#{bin}/memento-mcp --version")
    assert_match "Generic vault sync toolkit", shell_output("#{bin}/memento-vault-sync --help")
    assert_match "Install Memento", shell_output("#{bin}/memento-agent-install --help")
  end
end
