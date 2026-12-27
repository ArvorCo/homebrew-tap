class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.26/memento-v0.4.26-aarch64-apple-darwin.tar.gz"
      sha256 "29eab19425e6b24f05e8c694fe55f5076fd36195efaaca2f7410c188520e4167"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.26/memento-v0.4.26-x86_64-apple-darwin.tar.gz"
      sha256 "d7bcf9d6e63ef67bdb7e1b3e42eac572d19538d1017659fbaf3e3d7fdf99f86d"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.26/memento-v0.4.26-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "63a7b6ea088d65bcfe562d5763b83a3da272335a8761c2711ce076b97af6a9e3"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.26/memento-v0.4.26-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b402cbefc8269bad501a4c4d26a527e68c7ab5cfabf9773879e9b69fc8c8ceed"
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
