class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.37/memento-v0.4.37-aarch64-apple-darwin.tar.gz"
      sha256 "70fe9a04fe202c5a85d6ac012ede1a4a6c28ddb75968fe453022e91e564744f6"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.37/memento-v0.4.37-x86_64-apple-darwin.tar.gz"
      sha256 "b70014935adf63cfbf3092cb267769af90147c1226555eafea1ab5c36e694663"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.37/memento-v0.4.37-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "10f7c4d4577b30ad60db0a477b7dd55ee9c5758b671d4854198e71d094ef1d01"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.37/memento-v0.4.37-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d079c30961de5c2fc251b6668b2f80c1a74d66cc60f4a505bcde1c10cb88cb27"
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
