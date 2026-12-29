class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.34/memento-v0.4.34-aarch64-apple-darwin.tar.gz"
      sha256 "a35262495e8ed84cef793b275b7cd77ad9eb74f1780d5110d517525f59caaf0f"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.34/memento-v0.4.34-x86_64-apple-darwin.tar.gz"
      sha256 "db02d61a59603f3b80c7bb3831806cdcbee69491192985dc1512708442b6a8c6"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.34/memento-v0.4.34-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "c5d53a713629b9d065acb7ffe58b8b29cc8d3649a7ff29d3c0e5162d312a488b"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.34/memento-v0.4.34-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "01b79cc75e5bef41bba3a938234ea09717d3edb54fc8811f1cab32f1552285d6"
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
