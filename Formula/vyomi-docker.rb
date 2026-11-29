# Homebrew formula for vyomi-docker — the Docker-substrate launcher for the
# Free / Lite / Pro tiers. Installs only the `vyomi` wrapper + the pull-only
# docker-compose.cloudlite.yml; `vyomi up` = `docker compose up`. NO Multipass.
#
#   brew tap vyomi-cloud/tap
#   brew install vyomi-docker
#
# For real VMs (Max tier) use the `vyomi` formula instead — the two
# conflict (both install a `vyomi` binary).
#
# Auto-updated by .github/workflows/release.yml (url + sha256 + version bumped
# to the release tarball, committed to vyomi-cloud/homebrew-tap).
class VyomiDocker < Formula
  desc "Vyomi (Docker) — Free/Lite/Pro: docker compose up, no Multipass"
  homepage "https://vyomi.cloud"
  url "https://github.com/vyomi-cloud/appliance/releases/download/v4.1.3/vyomi-4.1.3.tar.gz"
  sha256 "47385759fd2bbf0c19515495fc4627cd62a03fef69a3c37cd3d4e7fae1ddd9cd"
  license :cannot_represent  # BSL 1.1 — not in SPDX simple form
  version "4.1.3"

  # No `conflicts_with "cloud-learn"`: that name is an alias of the `vyomi`
  # formula, and checking it makes Homebrew load a second formula from this
  # third-party tap, which current Homebrew refuses ("untrusted tap") — so
  # `brew install vyomi-cloud/tap/vyomi-docker` failed outright. Both formulas
  # install bin/vyomi, so Homebrew still refuses to link one over the other.

  def install
    # Minimal: the thin Docker wrapper + the pull-only compose file. The
    # wrapper resolves the compose path relative to itself, so the Homebrew
    # share/ layout works without extra config.
    bin.install "packaging/docker/vyomi" => "vyomi"
    (share/"vyomi-docker").install "docker-compose.cloudlite.yml"
  end

  def caveats
    <<~EOS
      vyomi-docker runs the simulator via Docker. Install Docker Desktop first:
        brew install --cask docker

      Then:
        vyomi up      # docker compose up → http://localhost:9000
        vyomi down

      AI coding agents (Claude Code):
        claude mcp add --scope user vyomi -- vyomi-tunnel mcp

      Free/Lite = full API/SDK conformance (no compute); Pro unlocks EC2-on-Docker
      with SSH. For real VMs (Max tier), use the `vyomi` formula.
    EOS
  end

  test do
    assert_match "Docker substrate", shell_output("#{bin}/vyomi --help")
  end
end
