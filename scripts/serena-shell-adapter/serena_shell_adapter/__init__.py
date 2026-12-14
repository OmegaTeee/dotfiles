"""Registration entry point for the shell-lsp SolidLSP adapter.

Serena discovers this via the ``solidlsp.language_server_registration``
entry-point group declared in pyproject.toml.
"""

from solidlsp.ls_config import (
    ExternalLanguageServerId,
    FilenameMatcher,
    LanguageServerRegistry,
)

from .server import ShellLspServer


def register() -> None:
    """Register the ``shell`` language server (shell-lsp binary)."""
    LanguageServerRegistry.get_instance().register(
        ExternalLanguageServerId(
            key="shell",
            matcher=FilenameMatcher(".sh", ".bash", ".zsh"),
            implementation=ShellLspServer,
            priority=2,
        )
    )
