"""SolidLSP adapter for the external ``shell-lsp`` binary (bash/zsh support).

Serena's built-in ``bash`` language server
- only matches ``.sh``/``.bash`` files (no ``.zsh``), and
- hardcodes the npm ``bash-language-server`` executable with no override.

This adapter registers a ``shell`` language server that launches the
locally installed ``shell-lsp`` binary (``shell-lsp serve``) and matches
``.sh``, ``.bash``, and ``.zsh`` files. It follows the same shape as
Serena's built-in Marksman adapter.

Optional ``ls_specific_settings["shell"]`` entries:
    - shell_lsp_path: absolute path to the shell-lsp binary
      (default: ``shell-lsp`` on PATH, else ``~/.local/bin/shell-lsp``).
"""

import logging
import os
import shutil

from solidlsp.ls import (
    LanguageServerDependencyProvider,
    LanguageServerDependencyProviderSinglePath,
    SolidLanguageServer,
)
from solidlsp.ls_config import LanguageServerConfig
from solidlsp.settings import SolidLSPSettings

log = logging.getLogger(__name__)


class ShellLspServer(SolidLanguageServer):
    """Provides shell (bash/zsh) support via the external shell-lsp binary."""

    class DependencyProvider(LanguageServerDependencyProviderSinglePath):
        def _get_or_install_core_dependency(self) -> str:
            """Locate the shell-lsp binary and return its path."""
            candidates: list[str] = []
            configured = self._custom_settings.get("shell_lsp_path")
            if configured:
                candidates.append(configured)
            on_path = shutil.which("shell-lsp")
            if on_path:
                candidates.append(on_path)
            candidates.append(os.path.expanduser("~/.local/bin/shell-lsp"))
            for path in candidates:
                if path and os.path.exists(path):
                    return path
            raise FileNotFoundError(
                "shell-lsp binary not found. Install shell-lsp "
                "(see README.md in this directory) or set "
                "ls_specific_settings.shell.shell_lsp_path in the project configuration."
            )

        def _create_launch_command(self, core_path: str) -> list[str]:
            return [core_path, "serve"]

    def __init__(
        self,
        config: LanguageServerConfig,
        repository_root_path: str,
        solidlsp_settings: SolidLSPSettings,
    ):
        super().__init__(
            config,
            repository_root_path,
            None,
            "shell",
            solidlsp_settings,
        )

    def _create_dependency_provider(self) -> LanguageServerDependencyProvider:
        return self.DependencyProvider(self._custom_settings, self._ls_resources_dir)

    def _create_base_initialize_params(self) -> dict:
        """
        Returns the initialize params for the shell-lsp server.
        Mirrors the parameter shape used by Serena's built-in bash adapter.
        """
        initialize_params: dict = {
            "locale": "en",
            "capabilities": {
                "textDocument": {
                    "synchronization": {"didSave": True, "dynamicRegistration": True},
                    "completion": {"dynamicRegistration": True, "completionItem": {"snippetSupport": True}},
                    "definition": {"dynamicRegistration": True},
                    "references": {"dynamicRegistration": True},
                    "documentSymbol": {
                        "dynamicRegistration": True,
                        "hierarchicalDocumentSymbolSupport": True,
                        "symbolKind": {"valueSet": list(range(1, 27))},
                    },
                    "hover": {"dynamicRegistration": True, "contentFormat": ["markdown", "plaintext"]},
                    "signatureHelp": {"dynamicRegistration": True},
                    "codeAction": {"dynamicRegistration": True},
                },
                "workspace": {
                    "workspaceFolders": True,
                    "didChangeConfiguration": {"dynamicRegistration": True},
                    "symbol": {"dynamicRegistration": True},
                },
            },
        }
        return initialize_params

    def _start_server(self) -> None:
        """
        Starts the shell-lsp server process and waits for initialization.
        """

        def register_capability_handler(_params: dict) -> None:
            return

        def window_log_message(msg: dict) -> None:
            log.info(f"LSP: window/logMessage: {msg}")

        def do_nothing(_params: dict) -> None:
            return

        self.server.on_request("client/registerCapability", register_capability_handler)
        self.server.on_notification("window/logMessage", window_log_message)
        self.server.on_notification("$/progress", do_nothing)
        self.server.on_notification("textDocument/publishDiagnostics", do_nothing)

        log.info("Starting shell-lsp server process")
        self.server.start()
        initialize_params = self._create_initialize_params()

        log.info("Sending initialize request from LSP client to shell-lsp server and awaiting response")
        init_response = self.server.send.initialize(initialize_params)
        log.debug(f"Received initialize response from shell-lsp server: {init_response}")

        # Verify the capabilities Serena's symbol tooling depends on.
        capabilities = init_response["capabilities"]
        assert "completionProvider" in capabilities, "shell-lsp must report a completionProvider"
        assert "documentSymbolProvider" in capabilities, "shell-lsp must report a documentSymbolProvider"
        assert "definitionProvider" in capabilities, "shell-lsp must report a definitionProvider"

        self.server.notify.initialized({})
        log.info("shell-lsp server initialization complete")
