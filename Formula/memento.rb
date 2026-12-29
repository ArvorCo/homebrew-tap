class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.36/memento-v0.4.36-aarch64-apple-darwin.tar.gz"
      sha256 "6b1e16ac63135ce6f0e2ec4cbe6747c10562ad6b6f8104618e617696f2655059"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.36/memento-v0.4.36-x86_64-apple-darwin.tar.gz"
      sha256 "f0303787c45bd2aba4311d2b29fb73ca80c61d61d23715123c458f2e9500eba9"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.36/memento-v0.4.36-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "549877fb82b0b99ccb577ca000795873cd3dacbcb0b67fb03cb32a8df5010bbe"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.36/memento-v0.4.36-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "cec55038a7bd45c631d5ba73386bdbf90f2ad8e449ca9a56ac627eab42c6ab70"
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
