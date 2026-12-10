class Primitive < Formula
  desc "Official Primitive CLI"
  homepage "https://primitive.dev"
  url "https://registry.npmjs.org/primitive/-/primitive-3.0.0.tgz"
  sha256 "d96091e56d33b3c6ab4368f1f4f4fcc77eb62661847dcf5cc88b5c1d27496294"
  license "MIT"

  livecheck do
    url "https://registry.npmjs.org/primitive/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    root_url "https://github.com/primitivedotdev/homebrew-tap/releases/download/primitive-3.0.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "48f191c9d2261eaf3f04a7f3f514d3a39500fbc4e02ff174fad1f5958f056b3d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "162cadb847c552b74a0793f85426c310bdc8a165c0f57eb40cac425689ef8242"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "94558394bf65e8bca7c6b1ec561db1e9c54bc30cdf9d6cdfbf67df0b3a248549"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "5b4f6d8d07b6bf1bb4beae3199d1248fe7aade72d2817675b44265dcd4f5ee45"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec/"bin/primitive", libexec/"bin/prim"
    man1.install "man/primitive.1"
    generate_completions_from_executable(bin/"primitive", "completion")
  end

  test do
    assert_match "operationId", shell_output("#{bin}/primitive list-operations")
    assert_match "primitive/#{version}", shell_output("#{bin}/prim --version")

    # The generated shell completions must be sourceable scripts, not the CLI's
    # human-readable setup instructions. Earlier completions shipped the
    # instructional text into bash_completion.d, where the shell tried to
    # execute it ("Setup: command not found"). Guard against that regression by
    # asserting the installed files are real completion scripts.
    assert_match "complete -F _primitive_autocomplete",
                 (bash_completion/"primitive").read
    refute_match "Setup Instructions", (bash_completion/"primitive").read
    assert_match "#compdef primitive", (zsh_completion/"_primitive").read
    assert_match "complete -c primitive",
                 (fish_completion/"primitive.fish").read
  end
end
