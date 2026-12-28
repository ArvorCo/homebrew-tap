class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.30/memento-v0.4.30-aarch64-apple-darwin.tar.gz"
      sha256 "63c65bc3937d03b34170cd28c156f6d84ea3052c384aca242219ca0d237c1c98"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.30/memento-v0.4.30-x86_64-apple-darwin.tar.gz"
      sha256 "d76da55fb42766a23b99feba25baff198be71c3de95695ab89d8de3a6bd0bb83"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.30/memento-v0.4.30-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "33f0429118d329beed1c4fac1d0fd1aafa1cf8c6ac29638b0a993e4a31a617b9"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.30/memento-v0.4.30-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "67b1e99541e411fc972651bba0687c15ed8569b28607629256e9ffd8d50eb704"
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
