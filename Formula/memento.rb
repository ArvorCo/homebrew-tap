class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.10/memento-v0.4.10-aarch64-apple-darwin.tar.gz"
      sha256 "5d5f6fa4b061fbceeac68633ffe609d8d2891dbd46fbd19705509081dfb3f460"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.10/memento-v0.4.10-x86_64-apple-darwin.tar.gz"
      sha256 "176b845da3e1d96a963fc5ed5c0c192e03ea5d84467d9b59916e6a682232ba46"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.10/memento-v0.4.10-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "76865c9f7ba86a5b07a2c17470ec653061182b124bda1fa17e1472e99432a191"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.10/memento-v0.4.10-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "244d04750e303c5d5ae9d4eba743c1cef36606f9ead90aae10f1d0a2ca062f6b"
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
