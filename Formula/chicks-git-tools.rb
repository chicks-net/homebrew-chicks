class ChicksGitTools < Formula
  desc "Git/GitHub tools: repos-summary, github_fix_https, apply-ruleset, add-scorecard"
  homepage "https://github.com/chicks-net/chicks-home"
  url "https://github.com/chicks-net/chicks-home/archive/refs/tags/v43.0.tar.gz"
  sha256 "f975dea8f70cb28e991eba5dab621b7cec59380c1241644290ddf0856e409303"
  license "GPL-2.0-only"

  depends_on "gh"
  depends_on "git"
  depends_on "jq"

  def install
    bin.install "bin/repos-summary"
    bin.install "github/github_fix_https"
    bin.install "github/apply-ruleset"
    bin.install "bin/add-scorecard"
    pkgshare.install "github/rulesets"
  end

  test do
    # Test repos-summary is installed and executable
    assert_path_exists bin/"repos-summary"
    assert_predicate bin/"repos-summary", :executable?

    # Test github_fix_https runs without crashing
    output = shell_output("#{bin}/github_fix_https 2>&1")
    assert_match(/could not identify repo url|not a git repository|already using ssh/i, output)

    # Test apply-ruleset requires arguments
    output = shell_output("#{bin}/apply-ruleset 2>&1", 1)
    assert_match(/not found|usage|argument|requires|ruleset/i, output)

    # Test add-scorecard prints usage with --help
    output = shell_output("#{bin}/add-scorecard --help")
    assert_match(/Usage: add-scorecard/, output)

    # Verify rulesets installed and are valid JSON
    assert_path_exists pkgshare/"rulesets/default-linear.json"
    assert_path_exists pkgshare/"rulesets/require-pr.json"
    system "jq", ".", "#{pkgshare}/rulesets/default-linear.json"
    system "jq", ".", "#{pkgshare}/rulesets/require-pr.json"
  end
end
