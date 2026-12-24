"""Run: python3 ~/Projects/dotfiles/bin/.local/scripts/test_agent_lane.py

Real git, jj and tmux (its own server) in a temporary home, with stand-ins for the agents, agenmux and ssh.
"""
import os
import pathlib
import re
import subprocess
import tempfile
import time

LANE = pathlib.Path(__file__).with_name("agent-lane")
failures = []


def check(what, ok):
    print("ok  " if ok else "FAIL", what)
    if not ok:
        failures.append(what)


def script(path, body):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("#!/usr/bin/env bash\n" + body)
    path.chmod(0o755)


with tempfile.TemporaryDirectory() as tmp:
    home = pathlib.Path(tmp)
    states = home / "states"
    states.write_text("")
    # Agents are idle unless a test puts "<pane> <state>" in states.
    script(home / ".tmux/plugins/agenmux/target/release/agenmux", f'''
        tmux list-panes -a -F '#{{pane_id}} #{{pane_current_command}}' | while read -r pane agent; do
            state=$(grep "^$pane " {states} | cut -d' ' -f2)
            printf '%s\\tt:1.0\\t%s\\t%s\\n' "$pane" "$agent" "${{state:-idle}}"
        done''')
    # Another machine: the home folder of this one, with no tmux pane to open windows next to.
    script(home / "bin/ssh", 'while [[ $1 == -o ]]; do shift 2; done; cd && env -u TMUX_PANE sh -c "$2"\n')
    script(home / "bin/claude", 'printf %s "${@: -1}" > "$HOME/prompt"; printf %s "$2" > "$HOME/name"; cat "$HOME/screen" 2>/dev/null; exec -a claude python3 -c "import time; time.sleep(60)"\n')
    env = {**os.environ, "HOME": tmp, "PATH": f"{home}/bin:{os.environ['PATH']}", "GIT_CONFIG_GLOBAL": "/dev/null",
           "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@t", "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@t",
           "JJ_CONFIG": "/dev/null", "JJ_USER": "t", "JJ_EMAIL": "t@t"}
    env.pop("TMUX", None)

    def run(*cmd, cwd=home):
        return subprocess.run(cmd, cwd=cwd, env=env, capture_output=True, text=True, timeout=20)

    def tmux(*args):
        return run("tmux", "-L", f"agent-lane-test-{os.getpid()}", *args)

    def in_lanes():
        return tmux("list-windows", "-t", "=git-repo lanes", "-F", "#{window_name}").stdout.split()

    def windows():
        return tmux("list-windows", "-a", "-F", "#{window_name}").stdout.split()

    tmux("-f", "/dev/null", "new-session", "-d", "-s", "t", "-x", "100", "-y", "30")
    env["TMUX"] = tmux("display", "-p", "#{socket_path},#{pid},0").stdout.strip()
    env["TMUX_PANE"] = tmux("list-panes", "-F", "#{pane_id}").stdout.strip()
    try:
        for vcs in ("git", "jj"):
            repo = home / "Projects" / f"{vcs}-repo"
            repo.mkdir(parents=True)
            run("git", "init", "-q", cwd=repo)
            (repo / "a.txt").write_text("a\n")
            run("git", "add", ".", cwd=repo)
            run("git", "commit", "-qm", "init", cwd=repo)
            if vcs == "jj":
                run("jj", "git", "init", "--colocate", cwd=repo)
            lane = home / "Projects/.worktrees" / repo.name / "one"

            def agent_lane(*args):
                return run(str(LANE), *args, cwd=repo)

            pane = agent_lane("new", "one", "claude", "hi").stdout.split(" ")[0]
            time.sleep(0.7)
            check(f"{vcs}: new gives the lane the repo's files and a window", (lane / "a.txt").exists() and "one" in windows())

            (lane / "b.txt").write_text("b\n")
            check(f"{vcs}: done keeps uncommitted edits", agent_lane("done", "one").returncode and (lane / "b.txt").exists())

            if vcs == "git":
                run("git", "add", ".", cwd=lane)
                run("git", "commit", "-qm", "b", cwd=lane)
                check("git: done keeps unmerged commits", agent_lane("done", "one").returncode and lane.exists())
                run("git", "merge", "-q", "one", cwd=repo)
            else:
                run("jj", "new", "one@", cwd=repo)

            for state in "working", "background":
                states.write_text(f"{pane} {state}\n")
                check(f"{vcs}: done leaves a {state} agent alone", agent_lane("done", "one").returncode and lane.exists())
            states.write_text("")

            finished = agent_lane("done", "one")
            check(f"{vcs}: done removes a merged lane and its window {finished.stderr if finished.returncode else ''}",
                  not finished.returncode and not lane.exists() and "one" not in windows())
            check(f"{vcs}: the merged work is in the repo", (repo / "b.txt").exists())

        def on_other(*args):
            return run(str(LANE), "--on", "other:Projects/git-repo", *args)

        prompt = "fix the 'ruck'\n\"$HOME\" isn't a path!"
        far_pane = on_other("new", "far", "claude", prompt).stdout.split(" ")[0]
        second = on_other("new", "far2", "claude", prompt)
        time.sleep(0.7)
        check(f"--on: lanes open in one session there {second.stderr if second.returncode else ''}",
              in_lanes() == ["far", "far2"])
        check("--on: the prompt arrives as written", (home / "prompt").read_text() == prompt)
        (home / "Projects/.worktrees/git-repo/far/c.txt").write_text("c\n")
        check("--on: a refusal there fails here", on_other("done", "far").returncode)

        def listed():
            lines = run(str(LANE), "list").stdout.splitlines()
            return sorted(tuple(re.split(" {2,}", line)[i] for i in (3, 1, 2)) for line in lines)

        states.write_text(f"{far_pane} working\n")
        check(f"list has each open lane once, with its state {listed()}",
              listed() == [("far", "working", "other:Projects/git-repo"), ("far2", "idle", "other:Projects/git-repo")])
        states.write_text("")
        (home / "Projects/.worktrees/git-repo/far/c.txt").unlink()
        on_other("done", "far")
        check("list drops a lane once it's done", [lane for lane, _, _ in listed()] == ["far2"])

        (home / "screen").write_text("Trust this folder?\n› 1. Yes\n  2. No\n")
        agent_lane("new", "menu", "claude")
        time.sleep(0.7)
        check("send doesn't answer an agent's question", agent_lane("send", "menu", "hi").returncode)
        check("done rejects a path as a lane name", agent_lane("done", "../jj-repo").returncode and repo.exists())

        repo = home / "Projects/git-repo"
        agent_lane("meta", "anim")
        agent_lane("new", "anim-lineout", "claude")
        time.sleep(0.7)
        check(f"meta: the orchestrator joins the lanes, and those it starts say so {in_lanes()}",
              sorted(in_lanes()) == ["anim-lineout", "far2", "meta"] and (home / "name").read_text() == "meta-anim: anim-lineout")
        env["TMUX_PANE"] = tmux("new-window", "-dP", "-F", "#{pane_id}").stdout.strip()
        check("meta: a second orchestrator hears of the first", agent_lane("meta", "play").stdout == "already here: meta-anim\n")
    finally:
        tmux("kill-server")

print(f"{len(failures)} failed")
raise SystemExit(1 if failures else 0)
