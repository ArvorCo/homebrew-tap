class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.31/memento-v0.4.31-aarch64-apple-darwin.tar.gz"
      sha256 "861c47c386688912e1ace93644360e3536208f1cd731b3b47e6e470711e15e22"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.31/memento-v0.4.31-x86_64-apple-darwin.tar.gz"
      sha256 "feac801c4e4cfe27330d75ef0700034b5f8decfc26a6b5e51ecc5750f9e5daef"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.31/memento-v0.4.31-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "3cbd6ac0e9e54d9291b7dd53313a26c5144a33c2b7542589078661f0cf0764f9"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.31/memento-v0.4.31-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "69d0dacd404e83deb6582c326995edf5e92fba1c0ed6b93eb8e9f1dd9330ea41"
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
