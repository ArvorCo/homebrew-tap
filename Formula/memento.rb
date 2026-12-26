class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.19/memento-v0.4.19-aarch64-apple-darwin.tar.gz"
      sha256 "371ac5fca7f08f54e791cd91dd4556820f5e2fb072f465c22a22e5aae7173d70"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.19/memento-v0.4.19-x86_64-apple-darwin.tar.gz"
      sha256 "981a24ca59df14060bc7f3faa8fdea718d6353072aafa4faff349930c0aa3060"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.19/memento-v0.4.19-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "6b55ccea233baff0092517bac496ccc6c8eb340f0548a5a3fd9641f581738234"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.19/memento-v0.4.19-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "1b17ad542a62433fec127e7ffcdc99b50001f099a7e67993d651d5af16b4b0d5"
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
