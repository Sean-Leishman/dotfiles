"""Run: python3 ~/Projects/dotfiles/bin/.local/scripts/test_agent_guard.py"""
import importlib.machinery
import importlib.util
import pathlib

_path = pathlib.Path(__file__).with_name("agent-guard")
_loader = importlib.machinery.SourceFileLoader("agent_guard", str(_path))
_spec = importlib.util.spec_from_loader("agent_guard", _loader)
guard = importlib.util.module_from_spec(_spec)
_loader.exec_module(guard)

CASES = {
    "deny": ["git push --force origin feature", "git push -f", "rm -rf /", "rm -rf ~",
             'psql -c "DROP DATABASE prod"', "git push origin :main",
             "bash <<'EOF'\nrm -rf ~\nEOF"],
    "ask": ["git push --force-with-lease origin feature", "git reset --hard HEAD~1", "git clean -fdx",
            "git checkout -- .", "git branch -D old", "git push origin main", "rm -rf src",
            "rm -rf /tmp/x src", 'sqlite3 db "DELETE FROM users;"', "gh pr merge 12"],
    None: ["rm -rf /tmp/claude-1000/x", "rm -rf node_modules", "git push origin feature",
           "git push -u origin my-branch", "rm file.txt", "grep -rf patterns.txt .",
           "git reset --soft HEAD~1", 'sqlite3 db "DELETE FROM users WHERE id=3;"',
           "cat > notes.md <<'EOF'\nit denies DROP DATABASE and rm -rf /\nEOF",
           "python3 - <<'EOF'\nprint('git reset --hard')\nEOF"],
}


failures = [(w, c, guard.decide(c)[0]) for w, cs in CASES.items() for c in cs if guard.decide(c)[0] != w]
for want, cmd, got in failures:
    print(f"FAIL want={want} got={got}: {cmd}")
print(f"{sum(map(len, CASES.values())) - len(failures)} passed, {len(failures)} failed")
raise SystemExit(1 if failures else 0)
