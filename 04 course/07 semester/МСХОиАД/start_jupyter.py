"""Portable JupyterLab launcher with isolated .venv and centralized state/cache."""

from copy import deepcopy
import json
import os
from pathlib import Path
import sys
from urllib.error import URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen
import webbrowser

from jupyter_server.serverapp import list_running_servers
from jupyter_server.services.contents.filecheckpoints import AsyncFileCheckpoints
from jupyter_server.services.kernels.kernelmanager import ServerKernelManager
from jupyterlab.labapp import LabApp
from traitlets.config import Config


ROOT = Path(__file__).resolve().parent
STATE = ROOT / ".jupyter"
VENV = ROOT / ".venv"

KERNEL_STARTUP_CODE = '''"""Keep mglearn's joblib caches out of the notebook folders."""


def _configure_workspace_cache():
    import importlib.util
    import os
    from pathlib import Path

    if importlib.util.find_spec("mglearn") is None:
        return

    import joblib

    state = Path(os.environ["MSHOAD_JUPYTER_STATE"])
    try:
        relative = Path.cwd().resolve().relative_to(state.parent.resolve())
    except ValueError:
        relative = Path("root")
    cache = state / "cache" / relative
    original_init = joblib.Memory.__init__

    def cache_init(self, location=None, *args, **kwargs):
        if location == "cache":
            location = str(cache)
        return original_init(self, location, *args, **kwargs)

    joblib.Memory.__init__ = cache_init
    try:
        importlib.import_module("mglearn")
    finally:
        joblib.Memory.__init__ = original_init


_configure_workspace_cache()
del _configure_workspace_cache
'''


def ensure_kernel_startup() -> Path:
    STATE.mkdir(parents=True, exist_ok=True)
    startup_file = STATE / "kernel_startup.py"
    startup_file.write_text(KERNEL_STARTUP_CODE, encoding="utf-8")
    return startup_file


class CentralFileCheckpoints(AsyncFileCheckpoints):
    """Keep checkpoints outside notebook folders, retaining the folder hierarchy."""

    def checkpoint_path(self, checkpoint_id, path):
        if checkpoint_id != "checkpoint":
            self.no_such_checkpoint(path, checkpoint_id)
        relative = Path(self._get_os_path(path)).resolve().relative_to(Path(self.root_dir).resolve())
        directory = STATE / "checkpoints" / relative.parent
        directory.mkdir(parents=True, exist_ok=True)
        return str(directory / f"{relative.stem}-{checkpoint_id}{relative.suffix}")


class ProjectKernelManager(ServerKernelManager):
    """Always bind python3 kernel to local .venv (fallback: current interpreter)."""

    async def start_kernel(self, *args, **kwargs):
        if self.kernel_name == "python3" and self.provisioner is None:
            venv_python = VENV / "Scripts" / "python.exe"
            if venv_python.is_file():
                environment = VENV
                python = venv_python
            else:
                python = Path(sys.executable)
                environment = python.parent.parent

            startup_file = ensure_kernel_startup()
            self._kernel_spec = deepcopy(self.kernel_spec)
            self._kernel_spec.argv[0] = str(python)
            self._kernel_spec.env.update({
                "VIRTUAL_ENV": str(environment),
                "PATH": str(python.parent) + os.pathsep + os.environ.get("PATH", ""),
                "PYTHONDONTWRITEBYTECODE": "1",
                "MSHOAD_JUPYTER_STATE": str(STATE),
            })
            self._kernel_spec.argv.append(
                "--IPKernelApp.exec_files="
                + json.dumps([str(startup_file)], ensure_ascii=False)
            )
            self.log.info("Notebook Python: %s", python)
        return await super().start_kernel(*args, **kwargs)


def existing_server():
    """Ignore stale Jupyter runtime records and reuse a live server at this root."""
    for server in list_running_servers():
        if Path(server.get("root_dir", "")).resolve() != ROOT:
            continue
        token = server.get("token", "")
        request = Request(server["url"] + "api/status")
        if token:
            request.add_header("Authorization", "token " + token)
        try:
            with urlopen(request, timeout=2) as response:
                if response.status == 200:
                    return server
        except (OSError, URLError):
            continue
    return None


def main():
    ensure_kernel_startup()
    server = existing_server()
    if server:
        print("JupyterLab is already running for this folder.")
        if "--no-browser" not in sys.argv:
            url = server["url"] + "lab"
            if server.get("token"):
                url += "?" + urlencode({"token": server["token"]})
            webbrowser.open(url)
        return

    os.chdir(ROOT)
    config = Config()
    config.ServerApp.root_dir = str(ROOT)
    config.ServerApp.ip = "127.0.0.1"
    config.ServerApp.port = 8889
    config.ServerApp.port_retries = 20
    config.MappingKernelManager.kernel_manager_class = "start_jupyter.ProjectKernelManager"
    config.ContentsManager.checkpoints_class = CentralFileCheckpoints
    app = LabApp.initialize_server(argv=sys.argv[1:], config=config)
    app.start()


if __name__ == "__main__":
    main()
