# Generated from packaging/nomad-db.rb.template in gbfsoft/nomad-db by its
# release workflow. Edit the template there, not this file.
class NomadDb < Formula
  desc "Deterministic single-writer mobility layer for PostgreSQL"
  homepage "https://github.com/gbfsoft/nomad-db"
  url "https://gbfsoft.github.io/nomad-db/brew/nomad-db-1.4.0.tar.gz"
  sha256 "af596acc30edb6c05f5b9c0b56181df5a95acfd5ba050faa224121de960369af"
  license "MIT"

  def install
    # Holds the operator's .env across upgrades: nomad reads ./.env from its
    # own tree, and Homebrew replaces that tree with every version.
    (etc/"nomad-db").mkpath
    cp ".env.template", etc/"nomad-db/env.template"

    (share/"nomad-db").install Dir["*", ".env*.template"]
    (share/"nomad-db").install_symlink etc/"nomad-db/.env"

    (bin/"nomad").write <<~SH
      #!/bin/bash
      set -euo pipefail
      exec "#{opt_share}/nomad-db/nomad" "$@"
    SH
    chmod 0755, bin/"nomad"
  end

  def caveats
    <<~TEXT
      nomad reads its configuration from #{etc}/nomad-db/.env, which upgrades
      leave alone. To create it:
        install -m 600 #{etc}/nomad-db/env.template #{etc}/nomad-db/.env

      To run a node on this Mac, see
        #{opt_share}/nomad-db/docs/macOS.md
    TEXT
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/nomad version").strip
  end
end
