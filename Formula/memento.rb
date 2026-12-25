class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.9/memento-v0.4.9-aarch64-apple-darwin.tar.gz"
      sha256 "0589ec9da2cdbd135ee7a9e3f7d36df6b0c5c00c9c8bf41f15bd54e7a3b14638"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.9/memento-v0.4.9-x86_64-apple-darwin.tar.gz"
      sha256 "f9df67a4893a04cfccaa23f5528b2cb973ecbe693e4eb2c6ef33797b8c72e5bf"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.9/memento-v0.4.9-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "628d48b67641e06fa6e7415f6e9bef572dc19213599ef36f5787d7386da073dc"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.9/memento-v0.4.9-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "5a71efbe8e8e79d5731e16da677174e8f2b9e8fef2cd9bdf95a7cbc7a6db2357"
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
