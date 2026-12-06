# ~/.bash_profile: read by LOGIN shells only (Terminal.app, iTerm, ssh, an editor resolving its environment).
# Holds environment that child processes inherit: exported variables and PATH.
# Interactive setup (prompt, aliases, completion, functions, mise activate) lives in ~/.bashrc,
# which is sourced at the end of this file for interactive login shells.

if [[ "${OSTYPE}" != "linux-gnu" ]]; then

# Determine system architecture to set appropriate Homebrew prefix
UNAME_MACHINE="$(/usr/bin/uname -m)"

if [[ "${UNAME_MACHINE}" == "arm64" ]]; then
    # ARM64 (Apple Silicon) macOS configuration
    HOMEBREW_PREFIX="/opt/homebrew"
else
    # Intel macOS configuration
    HOMEBREW_PREFIX="/usr/local"
fi

# Homebrew init
export HOMEBREW_PREFIX
export HOMEBREW_CELLAR="${HOMEBREW_PREFIX}/Cellar"
# Add Homebrew bins to PATH
export PATH="${HOMEBREW_PREFIX}/bin:${HOMEBREW_PREFIX}/sbin${PATH+:$PATH}"
# Add Homebrew man pages to MANPATH
export MANPATH="${HOMEBREW_PREFIX}/share/man${MANPATH+:$MANPATH}"
# Add Homebrew info pages to INFOPATH
export INFOPATH="${HOMEBREW_PREFIX}/share/info${INFOPATH+:$INFOPATH}"

# Load local custom configuration (if it exists): machine-specific PATH and exports
[[ -f "${HOME}/.bash_local" ]] && . "${HOME}/.bash_local"

# Google Cloud SDK: updates PATH
[[ -r "${HOMEBREW_PREFIX}/share/google-cloud-sdk/path.bash.inc" ]] && . "${HOMEBREW_PREFIX}/share/google-cloud-sdk/path.bash.inc"

fi

# Set AWS STS regional endpoints to use regional endpoints instead of global
export AWS_STS_REGIONAL_ENDPOINTS="regional"

# Enable GKE GCLOUD AUTH plugin for Kubernetes cluster authentication
export USE_GKE_GCLOUD_AUTH_PLUGIN=True

# Added by LM Studio CLI (lms)
PATH="${HOME}/.lmstudio/bin:$PATH"
# End of LM Studio CLI section

# mise for non-interactive login shells (scripts, `bash -lc ...`): shims resolve tool versions per directory.
# Interactive shells use `mise activate` in ~/.bashrc instead, which puts real install paths ahead of shims.
[[ $- != *i* ]] && export PATH="${MISE_DATA_DIR:-${HOME}/.local/share/mise}/shims:${PATH}"

# Interactive login shells also get the interactive setup
[[ $- == *i* && -f "${HOME}/.bashrc" ]] && . "${HOME}/.bashrc"
