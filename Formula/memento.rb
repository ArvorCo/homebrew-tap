class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.23/memento-v0.4.23-aarch64-apple-darwin.tar.gz"
      sha256 "646f6ce9c7a6e63f26f21a25c2e121dd59914d376ef7b9637cbb91c1f5f3c924"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.23/memento-v0.4.23-x86_64-apple-darwin.tar.gz"
      sha256 "df785cc08469a26a1f5abf1419efa18d3835d7300be9d48091d5dfc22a1c28db"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.23/memento-v0.4.23-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "917df76882fd9990c9920cacb436a79c771fd7f09b816c092f43640a47f9f7e2"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.23/memento-v0.4.23-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "62a40b586837523fb3444ebcd5cc353c2476c21ed9dfc2fc7a6cc692617c1cc1"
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
