# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.13.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.13.0/handybox-daemon-linux-arm64"
    sha256 "ea67f60e5849233a3b0d08fe4f76f6851ed3b455275368c7972c9f856cd40739"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.13.0/handybox-daemon-linux-amd64"
    sha256 "dfe34b0e3cb7aee60bb534ef59c08f9f19e4a3a7cb40ea2ed5ee15b7bfdc6ec2"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.13.0/handybox-daemon-linux-amd64.minisig"
    sha256 "3f623ea9212efac57d0eaab9e85767ef1be21853da42b71ce4241afb4eddcd55"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.13.0/handybox-daemon-linux-arm64.minisig"
    sha256 "6ea27edbbd119776e0a2461afecde21e3c092bdecbf81bd4753e44834da3f11c"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.13.0/handybox-daemon-helper-linux-amd64"
    sha256 "0b58a4318945a784590b1c61834d66b0c8a5b2659c13881deee73b9bdea832cd"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.13.0/handybox-daemon-helper-linux-arm64"
    sha256 "95ccba92e781e4baa172cc6f7897cd8455d7d0c73523456e0b52d3c157f97b82"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.13.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "159707f4e211e8febcbc6ecf5e4ca932300fef5d2937c81f728edd30eec915ef"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.13.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "cfe24f9255b7139c24213dda982537b8fb4cc580505c0c5fe66fdfc48be4585b"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.13.0/install.sh"
    sha256 "aa699b4af00f6018eccb39789ff09a280f22acf8100eaf53fe5a3dfa5c679206"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.13.0/install.sh.minisig"
    sha256 "8c2746af80bfdcc7eff0943a4016bf1f087f5258708db30a43646d59189c31f4"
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
