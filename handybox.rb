# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.11.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.11.0/handybox-daemon-linux-arm64"
    sha256 "379727547c9bbb467bdb1ead70b861f8fac3343c6f0c7d902b2ec1d714dd9d15"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.11.0/handybox-daemon-linux-amd64"
    sha256 "c98460e11592a0daf37ab89958e546fb223802f4193c285f476fd3d0735bda37"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.11.0/handybox-daemon-linux-amd64.minisig"
    sha256 "f95c651268ea2126c682b6dfcca3cafc15d3a9ee38f27ea16c9f4dff45059970"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.11.0/handybox-daemon-linux-arm64.minisig"
    sha256 "842f452bea812bf29ecc7a5b42069064f0b4915f9f199bfcbb09caa4775836d1"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.11.0/handybox-daemon-helper-linux-amd64"
    sha256 "8e49ff8bf9d223cbe40146044039d26bca65ba0beb6c2e5141603a87e09ae9db"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.11.0/handybox-daemon-helper-linux-arm64"
    sha256 "e692d1cd00e2c615e65c9911fb1b5c72299248b6960e6ffcd9fe32a837091288"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.11.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "377d22869541a0c371a49846694f17ca16285e94b2bd8c944957c97813ad6d73"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.11.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "bb7e94800e9803ff762a96c61a59ca5966bafa20005a5bc7169acf889acaaaeb"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.11.0/install.sh"
    sha256 "0b159c25f34b6ae8e6ccc4976d72b1c3df9afe4538651e5173a24ecb493a1e96"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.11.0/install.sh.minisig"
    sha256 "267d75645a51ba0b90a84627e27e67e296c093d6578a695588e5ba407a916dbb"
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
