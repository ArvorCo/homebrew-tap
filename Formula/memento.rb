class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.18/memento-v0.4.18-aarch64-apple-darwin.tar.gz"
      sha256 "fbfa0c76c20d290af3881535313ae866b0e0d3814b09ccf0e8d7081cb1956322"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.18/memento-v0.4.18-x86_64-apple-darwin.tar.gz"
      sha256 "15e9762ab82dccf1aeef121870c295901b66dfc36a07b5d150c551614715f312"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.18/memento-v0.4.18-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "1fe1657477cbdcb150829110f6dd61ccfeb071f20534888f3c5a136392ff67bf"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.18/memento-v0.4.18-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c021cb87bceeedafb6cb57a4edea28fec767d0a3374b3a2ed5f4a19379734066"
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
