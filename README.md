# kibitz

The coding agent for professionals

https://github.com/user-attachments/assets/3f8df448-1c81-4ff2-8598-c48283a4dc00

## Prerequisites

* git
* npm

## Installation

1. Clone the repository:
```bash
git clone https://github.com/nick1udwig/kibitz.git
cd kibitz
```

2. Install dependencies:
```bash
npm install
```

3. Run the development server:
```bash
npm run dev
```

4. Open [http://localhost:3000](http://localhost:3000) in your browser.

## Configuration

1. Open the Settings panel in the UI
2. Enter your Anthropic API key ([Get one here](https://console.anthropic.com/)).
3. Optionally set a system prompt
4. Configure MCPs by running them using [ws-mcp](https://github.com/nick1udwig/ws-mcp) and then connecting to them in the Settings page

Note configuration is PER-PROJECT.
When creating a new project, it will use some, but not all, of the current project's configuration: the API key, model, and system prompt will be copied over, but MCP servers will not.

## Building for Kinode

1. Add a base to the endpoint by building with the `NEXT_PUBLIC_BASE_PATH` (MUST start with a `/`),
2. Change the default WS-MCP server URI by specifying `NEXT_PUBLIC_DEFAULT_WS_URI` (MUST start with a `/`),

like so:
```bash
NEXT_PUBLIC_BASE_PATH=/kibitz:kibitz:nick.kino NEXT_PUBLIC_DEFAULT_WS_URI=/fwd-ws:kibitz:nick.kino npm run build
```

and then copy the contents of `out/` into the package's `pkg/ui/` dir.

## PentAGI Auto-Install Helper

To automate installing and launching [PentAGI](https://github.com/vxcontrol/pentagi) on a Kali Linux host with the project
cloned under `/home/kali/github-tools/`, use the included helper script:

```bash
# From the repo root
./scripts/install_pentagi.sh
```

The script will:

- Detect your OS/architecture and download the matching official PentAGI installer
- Create and use the fixed path `/home/kali/github-tools/pentagi`
- Ensure Docker is running (attempts to start the service with `sudo` when needed)
- Extract the installer and run it with `sudo` (required for non-root users)

Prerequisites: Docker, wget, unzip, and `sudo` (unless you run the script as root). The script will attempt to auto-install
missing dependencies on Debian-based systems (using `apt-get` with `sudo` when required) before proceeding. If Docker is installed but the service is stopped, the script will try
to start it so the installer can proceed. The installer remains interactive for provider/search credentials, but the
download and launch steps are automated.

On Kali/Ubuntu/Debian systems, you can install the prerequisites with:

```bash
sudo apt update && sudo apt install -y docker.io unzip wget
```
