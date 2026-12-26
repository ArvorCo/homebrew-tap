class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.15/memento-v0.4.15-aarch64-apple-darwin.tar.gz"
      sha256 "d98f352be3e30239d449c1318f5e101c5c2115a2c0db9ca209a2d224eb181ad1"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.15/memento-v0.4.15-x86_64-apple-darwin.tar.gz"
      sha256 "93a0c6d237a1564c5a5a1dfcb29f252b08bba92d65b9d01680a10693a080709a"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.15/memento-v0.4.15-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "05b76d7f8fd25734b970206a98d3bdb1f41e082c3e49dbfaca27d4891eab4d6c"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.15/memento-v0.4.15-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "071d1e2073cf7a27cd41269359f6a7521859a93f97246a6c6c9fb99629014d71"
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
