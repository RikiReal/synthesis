#!/usr/bin/env python3
"""Local HTTP server for the Synthesis Kanban board backed by kanban/board.json."""

from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import subprocess
import tempfile
import threading
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any
from urllib.parse import unquote, urlparse

DEFAULT_COLUMNS = [
    {"id": "todo", "title": "Todo"},
    {"id": "in_progress", "title": "In Progress"},
    {"id": "needs_review", "title": "Needs Review"},
    {"id": "done", "title": "Done"},
]

VALID_ASSIGNEES = {"unassigned", "agent", "human"}
EDITABLE_FIELDS = {
    "title",
    "description",
    "status",
    "assignee",
    "branch",
    "worktree",
    "validation",
    "notes",
}


def utc_now() -> str:
    return dt.datetime.now(dt.timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def default_board_path() -> Path:
    try:
        top = subprocess.check_output(
            ["git", "rev-parse", "--show-toplevel"],
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
        if top:
            return Path(top) / "kanban" / "board.json"
    except (FileNotFoundError, subprocess.CalledProcessError):
        pass
    return Path.cwd() / "kanban" / "board.json"


class BoardStore:
    def __init__(self, path: Path) -> None:
        self.path = path
        self._lock = threading.Lock()
        self._ensure_exists()

    def _ensure_exists(self) -> None:
        if not self.path.exists():
            self.path.parent.mkdir(parents=True, exist_ok=True)
            self._write_unlocked({"columns": DEFAULT_COLUMNS, "tasks": []})

    def _read_unlocked(self) -> dict[str, Any]:
        self._ensure_exists()
        with self.path.open("r", encoding="utf-8") as fh:
            data = json.load(fh)
        if not isinstance(data, dict):
            raise ValueError("board.json must contain a JSON object")
        data.setdefault("columns", DEFAULT_COLUMNS)
        data.setdefault("tasks", [])
        return data

    def _write_unlocked(self, data: dict[str, Any]) -> None:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        fd, tmp_name = tempfile.mkstemp(
            prefix=".board.",
            suffix=".json.tmp",
            dir=str(self.path.parent),
        )
        try:
            with os.fdopen(fd, "w", encoding="utf-8") as fh:
                json.dump(data, fh, indent=2, ensure_ascii=False)
                fh.write("\n")
            os.replace(tmp_name, self.path)
        except Exception:
            if os.path.exists(tmp_name):
                os.unlink(tmp_name)
            raise

    def get_board(self) -> dict[str, Any]:
        with self._lock:
            board = self._read_unlocked()
            return {
                "columns": board["columns"],
                "tasks": board["tasks"],
                "boardPath": str(self.path),
            }

    @staticmethod
    def _next_id(tasks: list[dict[str, Any]]) -> str:
        max_num = 0
        for task in tasks:
            match = re.fullmatch(r"T-(\d+)", str(task.get("id", "")))
            if match:
                max_num = max(max_num, int(match.group(1)))
        return f"T-{max_num + 1:03d}"

    @staticmethod
    def _valid_statuses(board: dict[str, Any]) -> set[str]:
        return {str(col["id"]) for col in board.get("columns", DEFAULT_COLUMNS)}

    def create_task(self, payload: dict[str, Any]) -> dict[str, Any]:
        with self._lock:
            board = self._read_unlocked()
            title = str(payload.get("title", "")).strip()
            if not title:
                raise ValueError("Task title is required")

            valid_statuses = self._valid_statuses(board)
            status = str(payload.get("status", "todo")).strip() or "todo"
            if status not in valid_statuses:
                raise ValueError(f"Invalid status '{status}'")

            assignee = str(payload.get("assignee", "unassigned")).strip() or "unassigned"
            if assignee not in VALID_ASSIGNEES:
                raise ValueError(f"Invalid assignee '{assignee}'")

            now = utc_now()
            task = {
                "id": self._next_id(board["tasks"]),
                "title": title,
                "description": str(payload.get("description", "")).strip(),
                "status": status,
                "assignee": assignee,
                "branch": str(payload.get("branch", "")).strip(),
                "worktree": str(payload.get("worktree", "")).strip(),
                "validation": str(payload.get("validation", "")).strip(),
                "notes": str(payload.get("notes", "")).strip(),
                "createdAt": now,
                "updatedAt": now,
            }
            board["tasks"].append(task)
            self._write_unlocked(board)
            return task

    def update_task(self, task_id: str, payload: dict[str, Any]) -> dict[str, Any] | None:
        with self._lock:
            board = self._read_unlocked()
            valid_statuses = self._valid_statuses(board)

            target = next((t for t in board["tasks"] if t.get("id") == task_id), None)
            if target is None:
                return None

            for key in EDITABLE_FIELDS:
                if key not in payload:
                    continue
                val = str(payload[key]).strip()
                if key == "title" and not val:
                    raise ValueError("Task title cannot be empty")
                if key == "status" and val not in valid_statuses:
                    raise ValueError(f"Invalid status '{val}'")
                if key == "assignee" and val not in VALID_ASSIGNEES:
                    raise ValueError(f"Invalid assignee '{val}'")
                target[key] = val

            target["updatedAt"] = utc_now()
            self._write_unlocked(board)
            return target

    def delete_task(self, task_id: str) -> bool:
        with self._lock:
            board = self._read_unlocked()
            before = len(board["tasks"])
            board["tasks"] = [t for t in board["tasks"] if t.get("id") != task_id]
            if len(board["tasks"]) == before:
                return False
            self._write_unlocked(board)
            return True


class ReusableThreadingHTTPServer(ThreadingHTTPServer):
    allow_reuse_address = True


def make_handler(store: BoardStore, ui_path: Path) -> type[BaseHTTPRequestHandler]:
    class KanbanHandler(BaseHTTPRequestHandler):
        def log_message(self, format: str, *args: Any) -> None:
            # Keep terminal output quiet unless errors occur
            return

        def _send_json(self, status: int, data: Any) -> None:
            raw = json.dumps(data, ensure_ascii=False).encode("utf-8")
            self.send_response(status)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Length", str(len(raw)))
            self.end_headers()
            self.wfile.write(raw)

        def _send_html(self, path: Path) -> None:
            raw = path.read_bytes()
            self.send_response(HTTPStatus.OK)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Length", str(len(raw)))
            self.end_headers()
            self.wfile.write(raw)

        def _read_json_body(self) -> dict[str, Any]:
            length = int(self.headers.get("Content-Length", "0"))
            raw = self.rfile.read(length) if length > 0 else b"{}"
            parsed = json.loads(raw.decode("utf-8"))
            if not isinstance(parsed, dict):
                raise ValueError("Request body must be a JSON object")
            return parsed

        def do_GET(self) -> None:
            parsed = urlparse(self.path)
            if parsed.path in ("/", "/index.html"):
                self._send_html(ui_path)
                return
            if parsed.path == "/api/board":
                try:
                    self._send_json(HTTPStatus.OK, store.get_board())
                except Exception as exc:
                    self._send_json(HTTPStatus.INTERNAL_SERVER_ERROR, {"error": str(exc)})
                return
            self._send_json(HTTPStatus.NOT_FOUND, {"error": "Not found"})

        def do_POST(self) -> None:
            parsed = urlparse(self.path)
            if parsed.path == "/api/tasks":
                try:
                    payload = self._read_json_body()
                    task = store.create_task(payload)
                    self._send_json(HTTPStatus.CREATED, task)
                except ValueError as exc:
                    self._send_json(HTTPStatus.BAD_REQUEST, {"error": str(exc)})
                except Exception as exc:
                    self._send_json(HTTPStatus.INTERNAL_SERVER_ERROR, {"error": str(exc)})
                return
            self._send_json(HTTPStatus.NOT_FOUND, {"error": "Not found"})

        def do_PATCH(self) -> None:
            parsed = urlparse(self.path)
            if parsed.path.startswith("/api/tasks/"):
                task_id = unquote(parsed.path.removeprefix("/api/tasks/"))
                try:
                    payload = self._read_json_body()
                    task = store.update_task(task_id, payload)
                    if task is None:
                        self._send_json(HTTPStatus.NOT_FOUND, {"error": f"Task '{task_id}' not found"})
                        return
                    self._send_json(HTTPStatus.OK, task)
                except ValueError as exc:
                    self._send_json(HTTPStatus.BAD_REQUEST, {"error": str(exc)})
                except Exception as exc:
                    self._send_json(HTTPStatus.INTERNAL_SERVER_ERROR, {"error": str(exc)})
                return
            self._send_json(HTTPStatus.NOT_FOUND, {"error": "Not found"})

        def do_DELETE(self) -> None:
            parsed = urlparse(self.path)
            if parsed.path.startswith("/api/tasks/"):
                task_id = unquote(parsed.path.removeprefix("/api/tasks/"))
                try:
                    deleted = store.delete_task(task_id)
                    if not deleted:
                        self._send_json(HTTPStatus.NOT_FOUND, {"error": f"Task '{task_id}' not found"})
                        return
                    self._send_json(HTTPStatus.OK, {"deleted": task_id})
                except Exception as exc:
                    self._send_json(HTTPStatus.INTERNAL_SERVER_ERROR, {"error": str(exc)})
                return
            self._send_json(HTTPStatus.NOT_FOUND, {"error": "Not found"})

    return KanbanHandler


def main() -> None:
    parser = argparse.ArgumentParser(description="Run local Synthesis Kanban board server.")
    parser.add_argument(
        "--board",
        type=Path,
        default=default_board_path(),
        help="Path to board.json (defaults to <git-root>/kanban/board.json)",
    )
    parser.add_argument(
        "--ui",
        type=Path,
        default=Path(__file__).resolve().parent / "index.html",
        help="Path to index.html",
    )
    parser.add_argument(
        "--host",
        default="127.0.0.1",
        help="Bind host (default: 127.0.0.1)",
    )
    parser.add_argument(
        "--port",
        type=int,
        default=int(os.environ.get("KANBAN_PORT", "4173")),
        help="Bind port (default: 4173 or $KANBAN_PORT)",
    )
    args = parser.parse_args()

    store = BoardStore(args.board.resolve())
    server = ReusableThreadingHTTPServer((args.host, args.port), make_handler(store, args.ui.resolve()))

    print(f"Synthesis Kanban running at http://{args.host}:{args.port}")
    print(f"Board file: {store.path}")
    print("Press Ctrl+C to stop.")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopped.")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
