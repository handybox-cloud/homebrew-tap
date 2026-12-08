# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.3.1"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.3.1/handybox-daemon-linux-arm64"
    sha256 "6e39b770d3dbbe5a87e32722cb1f55e89be31d02f6ae2115825a23bd5ff43e7e"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.3.1/handybox-daemon-linux-amd64"
    sha256 "b78b5c37053b7e13b18cfc7716fdb0565beceeb5dc6591fbdd292eefe87f803e"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.3.1/handybox-daemon-linux-amd64.minisig"
    sha256 "3b7aa4526f633417e2147be1e2f4944dc7da54984fb26106da60c5d6a5696911"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.3.1/handybox-daemon-linux-arm64.minisig"
    sha256 "adfeabf23cb7d3687d7147bbfa2e79ceafa3128b4701ffa667472469c2b5037c"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.3.1/handybox-daemon-helper-linux-amd64"
    sha256 "15fd3a7e26de99971660a5fe5ccf1838aeced4a8467724c1d5a221aedf5483ae"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.3.1/handybox-daemon-helper-linux-arm64"
    sha256 "ff637dcfad6e90603171d5f5085dae4615a9e757002515b231f1668bb1b8cc8a"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.3.1/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "08a5cadddbbcceaae5ba3b8df047f780b47036dbef761a5e46bfae152314cbb7"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.3.1/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "46002d6951339c91d40ce1b2d33daf57ec645e9f9c5cc62709fe474fa819aad0"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.3.1/install.sh"
    sha256 "5f45839fc949449681cac1303ce75f6289c768ff8e501c15bc19975048a20261"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.3.1/install.sh.minisig"
    sha256 "8ab92a8b1fd2b32bb78598c6bb28c5b2791f3a1212162ffa86d7ab07d0e6f7b6"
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
