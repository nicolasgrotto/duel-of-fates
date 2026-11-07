import json
import os

SCRIPT_SECTIONS = ("orphans", "specks", "outline", "black", "snapped", "partial", "chroma")


class Report:
    def __init__(self):
        self.files = {}

    def file(self, name):
        if name not in self.files:
            self.files[name] = {"errors": [], "manual": [], "cleaned": {}, "stats": {}}
        return self.files[name]

    def error(self, name, code, message, x=None, y=None):
        entry = {"code": code, "message": message}
        if x is not None:
            entry["x"], entry["y"] = int(x), int(y)
        self.file(name)["errors"].append(entry)

    def manual(self, name, code, message, x=None, y=None):
        entry = {"code": code, "message": message}
        if x is not None:
            entry["x"], entry["y"] = int(x), int(y)
        self.file(name)["manual"].append(entry)

    def cleaned(self, name, section, count):
        if count:
            cleaned = self.file(name)["cleaned"]
            cleaned[section] = cleaned.get(section, 0) + int(count)

    def stat(self, name, key, value):
        self.file(name)["stats"][key] = value

    def error_count(self):
        return sum(len(entry["errors"]) for entry in self.files.values())

    def to_dict(self):
        return {"errors": self.error_count(), "files": {name: self.files[name] for name in sorted(self.files)}}

    def text(self):
        lines = [f"Erros: {self.error_count()}"]
        for name in sorted(self.files):
            entry = self.files[name]
            lines.append("")
            lines.append(name)
            stats = ", ".join(f"{key}={entry['stats'][key]}" for key in sorted(entry["stats"]))
            if stats:
                lines.append(f"  dados: {stats}")
            lines.append("  limpo por script: " + (", ".join(f"{key}={entry['cleaned'][key]}" for key in sorted(entry["cleaned"])) or "nada"))
            lines.append(f"  retoque manual: {len(entry['manual'])}")
            for item in entry["manual"]:
                lines.append("    " + _describe(item))
            lines.append(f"  erros: {len(entry['errors'])}")
            for item in entry["errors"]:
                lines.append("    " + _describe(item))
        return "\n".join(lines) + "\n"

    def save(self, folder):
        os.makedirs(folder, exist_ok=True)
        with open(os.path.join(folder, "report.json"), "w", encoding="utf-8", newline="\n") as handle:
            json.dump(self.to_dict(), handle, ensure_ascii=False, indent=1, sort_keys=True)
            handle.write("\n")
        with open(os.path.join(folder, "report.txt"), "w", encoding="utf-8", newline="\n") as handle:
            handle.write(self.text())


def _describe(item):
    where = f" em ({item['x']}, {item['y']})" if "x" in item else ""
    return f"{item['code']}{where}: {item['message']}"


def log_time(folder, label, automatic_seconds, manual_minutes=None):
    os.makedirs(folder, exist_ok=True)
    entry = {"label": label, "automatic_seconds": round(automatic_seconds, 3)}
    if manual_minutes is not None:
        entry["manual_minutes"] = manual_minutes
    with open(os.path.join(folder, "_time.jsonl"), "a", encoding="utf-8", newline="\n") as handle:
        handle.write(json.dumps(entry, sort_keys=True) + "\n")
