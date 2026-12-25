class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.8/memento-v0.4.8-aarch64-apple-darwin.tar.gz"
      sha256 "9ef41b5437c5d78ba4660dd5114ebfa917c1b77e3a42c408811d8259187194dd"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.8/memento-v0.4.8-x86_64-apple-darwin.tar.gz"
      sha256 "7f9573bfa64ed313c56287e9dee0d5378219421907e3f380f25b616d7476d5fc"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.8/memento-v0.4.8-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "cd8c41225c6f0c67bc069770443338fe5582700e96e0657ffa698db2e9ffb472"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.8/memento-v0.4.8-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "aa482a462b93de2be6e003d055c19364ccdd327c7b602a423e276e171ab56d56"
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
