class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.32/memento-v0.4.32-aarch64-apple-darwin.tar.gz"
      sha256 "06b1b9c8b9107fbd55774fe0e06ee0f499c3b287d47c539635375785a77e9ea8"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.32/memento-v0.4.32-x86_64-apple-darwin.tar.gz"
      sha256 "c41dfee40b17de1bf706b9c5b59bc8cb745900b286f0d031afa853520f3c56e3"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.32/memento-v0.4.32-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "8be3cf7cca22521df8c5702e5740a16265a672e47f947f842a11ca5543697eb1"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.32/memento-v0.4.32-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "7b5dd6d5f58b83aef1958b7ace8811ec9c75ae3ccae55e6dff82e69b1695e30c"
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
