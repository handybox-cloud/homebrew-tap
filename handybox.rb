# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.5.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.5.0/handybox-daemon-linux-arm64"
    sha256 "371d5423a6108ba144fca6fc352996c33ec001c821c09fb6416a9a06b681b0e2"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.5.0/handybox-daemon-linux-amd64"
    sha256 "5f102bde817616a9e6c93fe9a37b8daf2f425b551a23d422dc1d5d3046f02878"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.5.0/handybox-daemon-linux-amd64.minisig"
    sha256 "95262a19a3411d789ef738cc3ac43ff2d043b1ea0dea934767589bf424825448"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.5.0/handybox-daemon-linux-arm64.minisig"
    sha256 "ee2545c8ff189594d8bd915393cc47557508e7273b721e06ad39157f2af40672"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.5.0/handybox-daemon-helper-linux-amd64"
    sha256 "fbf768b4cb7bfeb069ff98053e68e6986a3934245a1d71052c3d6a2d02c6554f"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.5.0/handybox-daemon-helper-linux-arm64"
    sha256 "42515b667da0da8fc1c0b2d256fa3ece4534cee617437e40c4c0c0d6ba644992"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.5.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "f07f973878133fd89143aad490ef6863e31eda96336c09565a9b900036b69b6b"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.5.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "63f840f858bc9476e6d1ae5770b169a7566502846e96f50845e037cab94a92c9"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.5.0/install.sh"
    sha256 "0254ea790aa22b2210331b2cd32de98e35cc35f44df823345ceea928a8b68994"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.5.0/install.sh.minisig"
    sha256 "789c91faea57e0c7ca322a1a6a199791be02c27f88d85cffeb905e73fd4877ae"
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
