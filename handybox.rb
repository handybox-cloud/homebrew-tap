# typed: false
# frozen_string_literal: true

# Written by the daemon release workflow. Don't edit: the next release replaces it.
class Handybox < Formula
  desc "Connect a Linux server to Handybox as your own box"
  homepage "https://handybox.cloud"
  version "0.7.0"
  license :cannot_represent

  PUBLIC_KEY = "RWSHAPpzFuRqT8HiJahooV0GMPeedA6SyRANSdPOHyMVAM/x6ZtEU9OT".freeze

  depends_on "minisign" => :build
  depends_on :linux

  # A URL on every platform, so on a Mac depends_on :linux says Linux is required
  # instead of Homebrew failing with "formula requires at least a URL".
  on_arm do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.7.0/handybox-daemon-linux-arm64"
    sha256 "f3743428344772ad12205ca693ebb23dd073a06f1df83bc7d5a11795f1b3c1a7"
  end
  on_intel do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.7.0/handybox-daemon-linux-amd64"
    sha256 "b4795e30dc85253d1098d7b93e3350d5b30392c208c43a49357f22c85a8b3b97"
  end

  resource "signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.7.0/handybox-daemon-linux-amd64.minisig"
    sha256 "34cd4c4b8e7945a2f0e802d58d8bd8a28d3734bb09977a5f0ca4b4c8e47028af"
  end

  resource "signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.7.0/handybox-daemon-linux-arm64.minisig"
    sha256 "e9977345a8f6dcc0f2fac041efb7c9dc034db91098191bfe8918ebd89ef2d49b"
  end

  resource "helper-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.7.0/handybox-daemon-helper-linux-amd64"
    sha256 "570f26a3ee093b3e8d29a9e4301844ae6343fd7e997424aba35320b02b07344b"
  end

  resource "helper-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.7.0/handybox-daemon-helper-linux-arm64"
    sha256 "9480481bff766d926987819ab589e76555bfb317df7c753aa2ef1722fa5872da"
  end

  resource "helper-signature-amd64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.7.0/handybox-daemon-helper-linux-amd64.minisig"
    sha256 "da82c2399d35e8adb0e99762388a3983f35530e39d65b6768d4abc708f096894"
  end

  resource "helper-signature-arm64" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.7.0/handybox-daemon-helper-linux-arm64.minisig"
    sha256 "333e598b41228edcd5eede9450b4f3848d608ec82b86746a42ac7e436324ba11"
  end

  resource "installer" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.7.0/install.sh"
    sha256 "d5953ede87fe27107e39e598d1e54f1cf95d8906ba9e5deb0b84e88d656fd989"
  end

  resource "installer-signature" do
    url "https://github.com/handybox-cloud/releases/releases/download/daemon-v0.7.0/install.sh.minisig"
    sha256 "8ce1f4af89558c318fea5b679edb7e897ff4e266a309ebbb39a22fa556c75037"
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
