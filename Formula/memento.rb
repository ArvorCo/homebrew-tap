class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.27/memento-v0.4.27-aarch64-apple-darwin.tar.gz"
      sha256 "3aa2fd20f4215d31dae9213b2660700d6fa932a76f362f7a910418420af98649"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.27/memento-v0.4.27-x86_64-apple-darwin.tar.gz"
      sha256 "dcf47d5ba03bda6112b8ce22ebda870086a7522ff1f9f6f4b2bed45e0af69eb0"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.27/memento-v0.4.27-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "3c621d5f241fb251fc39b0fa2935946d140e994d837d40ea217a4af62ea8527f"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.27/memento-v0.4.27-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ac6ef684fa377396271b00662af0bf43fa7c0adfceac3eee119678b86a7dc001"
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
