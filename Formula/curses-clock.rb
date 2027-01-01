class CursesClock < Formula
  desc "Big curses clock that draws the time with fixed-size PSF fonts"
  homepage "https://github.com/chicks-net/curses-clock"
  url "https://github.com/chicks-net/curses-clock/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "9537947e0ab15e3d9f8591f00e00403f9ca7ca16229d1ae5465ba96a5943d50b"
  license "GPL-2.0-only"

  depends_on "pkgconf" => :build
  depends_on "glib"
  depends_on "json-glib"

  uses_from_macos "ncurses"

  def install
    # FONTDIR is compiled into cclock, which searches it right after ./fonts
    system "make", "install", "PREFIX=#{prefix}", "FONTDIR=#{pkgshare}/fonts"
  end

  test do
    assert_path_exists pkgshare/"fonts/spleen-12x24.psfu"

    # keep --write-config away from any real config directory
    ENV["XDG_CONFIG_HOME"] = "#{testpath}/config"
    ENV["XDG_STATE_HOME"] = "#{testpath}/state"

    # the command line
    assert_match "--write-config", shell_output("#{bin}/cclock --help")
    shell_output("#{bin}/cclock --bogus 2>&1", 1)
    assert_match "only makes sense", shell_output("#{bin}/cclock --force 2>&1", 1)
    system bin/"cclock", "--write-config"
    assert_path_exists testpath/"config/curses-clock/config.json"
    assert_match "already exists", shell_output("#{bin}/cclock --write-config 2>&1", 1)
    system bin/"cclock", "--write-config", "--force"

    # the clock itself, the way upstream's tests/smoke.sh runs it: curses
    # needs a terminal, so script(1) provides a pseudo-terminal and the "q"
    # on stdin is the keypress that quits once a frame is drawn. macOS
    # script and util-linux script disagree on how the command is passed.
    clock = "stty cols 80 rows 24; #{bin}/cclock"
    pty = if OS.mac?
      "script -q /dev/null sh -c '#{clock}'"
    else
      "script -qec '#{clock}' /dev/null"
    end
    # the raw terminal output can carry bytes that aren't valid UTF-8, which
    # makes assert_match raise instead of match, so scrub them out first
    output = pipe_output("TERM=xterm #{pty}", "q", 0).scrub
    assert_match "exiting because the user hit a key", output
  end
end
