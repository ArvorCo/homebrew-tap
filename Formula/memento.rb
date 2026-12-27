class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.28/memento-v0.4.28-aarch64-apple-darwin.tar.gz"
      sha256 "f21c6aed8087389fc107763a7152c5563f1712b27aadde9d8bb40fdb4bc57dcc"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.28/memento-v0.4.28-x86_64-apple-darwin.tar.gz"
      sha256 "2b6c1e0c6986cc9d1f587652c262f25dc97732e9625fcd60fd40780a097e670b"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.28/memento-v0.4.28-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "f91f1ffdecb23bab543e9cde213036f221860b63af659c1e49954fbf17a6ba32"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.28/memento-v0.4.28-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "15620e1923e37d66e5dae9c1dbba352c0898b98714da2cb3adec8e2ee2f70a11"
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
