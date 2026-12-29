class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.38/memento-v0.4.38-aarch64-apple-darwin.tar.gz"
      sha256 "7332157ced8aa1d50e9207e08482ff38c046ce173d51bf2deab67fc8bf72c837"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.38/memento-v0.4.38-x86_64-apple-darwin.tar.gz"
      sha256 "7f21178dee57a1575da8fd32c60007186e589356b958e3618e3becfe53ee0864"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.38/memento-v0.4.38-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "2a51d6d7c8c2b1930ec835e5cf2148dbb1c86cb6f7d13658db5a695887a3d80e"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.38/memento-v0.4.38-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "2868cb10639394717852381e70d996fbe3c5b2427e70c5ec24580930ceab4c0b"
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
