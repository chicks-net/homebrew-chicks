class GooglePlusPostsDumper < Formula
  desc "Convert Google+ Takeout archives to Markdown files"
  homepage "https://github.com/chicks-net/google-plus-posts-dumper"
  url "https://github.com/chicks-net/google-plus-posts-dumper/archive/refs/tags/v1.3.tar.gz"
  sha256 "a872af2eeac30e561b896132d1b2704a5c28a4c321f112240aec7890dbc5a4f3"
  license "GPL-2.0-only"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # Verify binary is installed and executable
    assert_path_exists bin/"google-plus-posts-dumper"
    assert_predicate bin/"google-plus-posts-dumper", :executable?

    # Test that running without arguments shows expected error/usage
    output = shell_output("#{bin}/google-plus-posts-dumper 2>&1", 101)
    assert_match(/usage|argument|required|directory/i, output)

    # Test with minimal directory structure
    (testpath/"input").mkpath
    (testpath/"output").mkpath
    system bin/"google-plus-posts-dumper", testpath/"input", testpath/"output"
    assert_path_exists testpath/"output"
  end
end
