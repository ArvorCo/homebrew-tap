class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.21/memento-v0.4.21-aarch64-apple-darwin.tar.gz"
      sha256 "28d66e95621c88f1443f4da921afb71c8d27d579f25fca9d7325f4044dc4acf6"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.21/memento-v0.4.21-x86_64-apple-darwin.tar.gz"
      sha256 "d4b8b73e01c7999f816e899e9835430d8c26b9a7c7bf5488ba962cbd9c58017e"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.21/memento-v0.4.21-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "447bb65ff564feb20ea6525f95feb6b51032def67c8cee7508021549bf03a85e"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.21/memento-v0.4.21-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8cdd76714b057d37a36036d7b0ee9fa2d46a5088d63c72c785cdf1bd9174d9e0"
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
