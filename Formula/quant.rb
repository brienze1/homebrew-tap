class Quant < Formula
  desc "Desktop application for quantitative development workflows"
  homepage "https://github.com/brienze1/quant"
  url "https://github.com/brienze1/quant/archive/refs/tags/v3.1.80.tar.gz"
  sha256 "7325234585380df98aa05e510d306fe9980fe70cf3d655e8276d1a468fb8fa08"
  license "MIT"

  depends_on "go" => :build
  depends_on "node" => :build

  def install
    system "go", "install", "github.com/wailsapp/wails/v2/cmd/wails@latest"
    wails = "#{ENV["GOPATH"]}/bin/wails"

    cd "frontend" do
      system "npm", "install", "--legacy-peer-deps"
    end

    # Inject the release tag so the app reports its true version
    # (GetVersion prefers this over the changelog's newest entry).
    system wails, "build", "-ldflags",
           "-X quant/internal/integration/entrypoint/controller.Version=v#{version}"

    if OS.mac?
      prefix.install "build/bin/quant.app"
      bin.write_exec_script prefix/"quant.app/Contents/MacOS/quant"
    else
      bin.install "build/bin/quant"
    end
  end

  test do
    assert_predicate bin/"quant", :exist?
  end
end
