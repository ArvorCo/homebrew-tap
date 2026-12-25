class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.11/memento-v0.4.11-aarch64-apple-darwin.tar.gz"
      sha256 "233a0cfbe3076d69e2dd553d407635a66c77676200c3df94b3df72f05512dec7"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.11/memento-v0.4.11-x86_64-apple-darwin.tar.gz"
      sha256 "5b321d8eee49eaf5a1905b30494fe4d239fbb8beee12e4cce864edb45cc3ab8e"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.11/memento-v0.4.11-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "1b820107572dfe98a1347b2204db7db6e7b8fac0eec44422f87bd51d71daed28"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.11/memento-v0.4.11-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "3ec8d5a0f1d9ba6aeb450aaed74922804ef15291f7b753653c20549257f01789"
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
