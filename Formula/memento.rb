class Memento < Formula
  desc "CPU-first local memory engine for humans and AI agents"
  homepage "https://github.com/ArvorCo/memento"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"
  depends_on "pandoc" => :recommended
  depends_on "poppler" => :recommended

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.25/memento-v0.4.25-aarch64-apple-darwin.tar.gz"
      sha256 "089596943ce5c64851d2981f6790ac6eaac6d9d759a1394b9600e0c8b3f49503"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.25/memento-v0.4.25-x86_64-apple-darwin.tar.gz"
      sha256 "f5498d36809fe1a14096897c34db75669291723711869d5734216cc2cd8a1bad"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.25/memento-v0.4.25-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "8299ba167f8b5050232675c6220b7cd27740495f831880b1ed010a5898a2c409"
    else
      url "https://github.com/ArvorCo/memento/releases/download/v0.4.25/memento-v0.4.25-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "cac19f542322f0a335455b5175facec812b7e0046779e644e082962533a3686e"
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
