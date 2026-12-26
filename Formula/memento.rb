class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.14/memento-v0.4.14-aarch64-apple-darwin.tar.gz"
      sha256 "9645309e5ce7d4e59d1d7c2f579f0563cbb009971c67c41dffe7490cb00e0f00"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.14/memento-v0.4.14-x86_64-apple-darwin.tar.gz"
      sha256 "31cfe5b2b140cf9627d414def5f4c86e971dee1bf9fda7b8ad9a0d943658dd32"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.14/memento-v0.4.14-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "0df5610ae1b9156377276cb192862bd9f88265965ab132341f9754f7cd231c13"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.14/memento-v0.4.14-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b3ba382f87ababd2041b4e5cbc652f4f4972eff47fe80a1592748fa904122367"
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
