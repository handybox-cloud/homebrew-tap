# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.16.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.16.0/handybox-daemon-linux-arm64"
    sha256 "42611fbd062507fb06b5ad399db2e259e456be82acd9668115c7af8e7db92cbd"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.16.0/handybox-daemon-linux-amd64"
    sha256 "7635a35063dd2911fa91916c89ec543f4cdf138092202433421a6c07b08365b5"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.16.0/handybox-daemon-linux-amd64.minisig"
    sha256 "4c04eff3e5eacf16d88260c5602ad9eb135eced609a0b7b31f6bcf62d3020261"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.16.0/handybox-daemon-linux-arm64.minisig"
    sha256 "e0dbc152b8554a5b8c3afb7a8923c3dd480cbff3f65f4951a807405010fd602c"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.16.0/handybox-daemon-helper-linux-amd64"
    sha256 "9445caa7015cbaefec1f0306bd879de801b5d0e1b47133874b347b61b54a628b"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.16.0/handybox-daemon-helper-linux-arm64"
    sha256 "31adf7ccdf03078525f01e30955c8d3eb2763c6427c049ccd42abe68650118ff"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.16.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "9837236419dd9b18b79a3db6cc98c061fec38b40543d92856d99a7eab03ba911"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.16.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "2f41ce33905145ab3a87d98a280103d569d1639b658d0845ebe6b76185ceaa56"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.16.0/install.sh"
    sha256 "ae9b60a0fd15791998081e5fe49628abcb6b01b688e7ecfe5b9c8033ee4bb761"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.16.0/install.sh.minisig"
    sha256 "26adb4c936afde346a93472f61fa0859d2f0952db54cb49276aebe6011ffb635"
  end

  def install
    arch = Hardware::CPU.arm? ? "arm64" : "amd64"
    binary = "handybox-daemon-linux-#{arch}"
    helper = "handybox-daemon-helper-linux-#{arch}"
    resource("signature-#{arch}").stage { buildpath.install "#{binary}.minisig" }
    resource("helper-#{arch}").stage { buildpath.install helper }
    resource("helper-signature-#{arch}").stage { buildpath.install "#{helper}.minisig" }
    resource("installer").stage { buildpath.install "install.sh" }
    resource("installer-signature").stage { buildpath.install "install.sh.minisig" }
    minisign = Formula["minisign"].opt_bin/"minisign"
    system minisign, "-V", "-q", "-P", PUBLIC_KEY, "-m", binary, "-x", "#{binary}.minisig"
    system minisign, "-V", "-q", "-P", PUBLIC_KEY, "-m", helper, "-x", "#{helper}.minisig"
    system minisign, "-V", "-q", "-P", PUBLIC_KEY, "-m", "install.sh", "-x", "install.sh.minisig"
    chmod 0755, [binary, helper, "install.sh"]
    inreplace "install.sh", /^BUNDLED_BINARY=.*$/, "BUNDLED_BINARY='#{opt_libexec}/handybox-daemon'"
    inreplace "install.sh", /^BUNDLED_HELPER=.*$/, "BUNDLED_HELPER='#{opt_libexec}/handybox-daemon-helper'"
    libexec.install binary => "handybox-daemon"
    libexec.install helper => "handybox-daemon-helper"
    bin.install "install.sh" => "handybox"
  end

  test do
    assert_match "handybox #{version}", shell_output("#{bin}/handybox --version")
  end
end
