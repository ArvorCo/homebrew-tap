class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.22/memento-v0.4.22-aarch64-apple-darwin.tar.gz"
      sha256 "2bdd45bdbf49e165269b8dad12a0409ae5e327726bc8e07ae222eb1069225336"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.22/memento-v0.4.22-x86_64-apple-darwin.tar.gz"
      sha256 "5509378473b8c2969e630bfa4fc0192bb76e810c71c9dfc9625fe071db6f6718"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.22/memento-v0.4.22-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "6ba64553e1dba3d3697dd1312de075c52159e266c9c155946390621b985a7b46"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.22/memento-v0.4.22-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "0e793ad1140d5a5b049626777d05c2a36f61e1753217c6e50c1a0a870be07957"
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
