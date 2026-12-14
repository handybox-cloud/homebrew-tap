# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.6.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.6.0/handybox-daemon-linux-arm64"
    sha256 "fbf28004a53a05d91b2fb2a37b2e6b1f49b7150701ec5e9bdff99de215851fc9"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.6.0/handybox-daemon-linux-amd64"
    sha256 "0b92f7370d2d4083e05dc579a80f3cc9250f1d50d5cb3b7088218e4bba903ad3"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.6.0/handybox-daemon-linux-amd64.minisig"
    sha256 "8fd6726808a8e6827d19cba2134192bbe954ed95e3d2986910a1a679d153a12a"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.6.0/handybox-daemon-linux-arm64.minisig"
    sha256 "0f2d9a26e930e748a682ca3596eeb6ed80fd19e7daac2dc79779f34a9fe27d09"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.6.0/handybox-daemon-helper-linux-amd64"
    sha256 "4599765f0d9e1089e8a3867d9cee1514463a6969b530889358a4e725877551d9"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.6.0/handybox-daemon-helper-linux-arm64"
    sha256 "b0395343549972200bbfff5c8dde28b3d2498caacaafe0b157637f63fa5d26d8"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.6.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "afefad01097abda44e56da9ca15b483b60534c016e404d7aa40bd54d4cb0127e"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.6.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "4b1d5aa28993a1a202305ef1095827c0a53d692a436a89ab2c2bd6dfb4a0c855"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.6.0/install.sh"
    sha256 "f1ff9665e5cbc29ccd1545273ba91707b6d228a6ea6fa6bce78e6887d9aa6b64"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.6.0/install.sh.minisig"
    sha256 "5082e5f3ba7256a326d54a828f06f66cf1bf3ce11f5c21be218636daf5aba945"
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
