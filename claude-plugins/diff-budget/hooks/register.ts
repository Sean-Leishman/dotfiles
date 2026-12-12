import type { Hook, Register } from 'claude-code'

type Dollar = Parameters<Hook<'turn.complete'>>[0]

// A size check on the uncommitted diff, because passing tests say nothing about how much was
// written to pass them. It counts; it does not judge. Two places it speaks:
//   - turn.complete: one line under the answer when the tree is over budget (for the person).
//   - a commit through Bash: refused once with the figures (for the model), so it trims or
//     says why the size is warranted. The same diff committed again goes through.
// Per-repo limits: .claude/diff-budget.json at the repo root, any of the three keys.
type Budget = { maxAddedLines: number; maxNewFiles: number; maxTestRatio: number }
const DEFAULTS: Budget = { maxAddedLines: 400, maxNewFiles: 8, maxTestRatio: 2 }
// Below this many added test lines the test/source ratio is noise (a bug fix with one test).
const MIN_TEST_LINES_FOR_RATIO = 100

const COMMIT = /\b(git(\s+-C\s+\S+|\s+-\S+)*\s+commit|jj\s+(commit|describe|split|squash))\b/
const TEST_PATH = /(^|\/)(tests?|__tests__|spec|specs)\/|\.(test|spec)\.[^/]+$|(^|\/)test_[^/]+$|_test\.[^/]+$/
// Generated or vendored: large by nature, and nobody wrote the lines.
const IGNORED = /(^|\/)(node_modules|vendor|dist|target)\/|\.lock$|(^|\/)package-lock\.json$|\.min\.[^/]+$/

type Stats = { added: number; removed: number; testAdded: number; newFiles: number; files: number }
type Run = (argv: readonly string[]) => Promise<{ exitCode: number; stdout: string }>

async function measure(run: Run): Promise<{ stats: Stats; root: string } | undefined> {
  const top = await run(['git', 'rev-parse', '--show-toplevel'])
  if (top.exitCode !== 0) return undefined
  const root = top.stdout.trim()
  const stats: Stats = { added: 0, removed: 0, testAdded: 0, newFiles: 0, files: 0 }
  const count = (path: string, added: number, removed: number, isNew: boolean) => {
    if (IGNORED.test(path)) return
    stats.files += 1
    stats.added += added
    stats.removed += removed
    if (TEST_PATH.test(path)) stats.testAdded += added
    if (isNew) stats.newFiles += 1
  }

  // Tracked changes, staged or not. Binary files report "-" and count as zero lines.
  const diff = await run(['git', '-C', root, 'diff', '--numstat', 'HEAD'])
  if (diff.exitCode !== 0) return undefined
  for (const line of diff.stdout.split('\n')) {
    const [a, r, path] = line.split('\t')
    if (path) count(path, Number(a) || 0, Number(r) || 0, false)
  }
  const staged = await run(['git', '-C', root, 'diff', '--cached', '--name-only', '--diff-filter=A', 'HEAD'])
  const stagedNew = new Set(staged.stdout.split('\n').filter(Boolean))
  stats.newFiles += [...stagedNew].filter(p => !IGNORED.test(p)).length

  // Untracked files are the other half of "new code"; numstat never sees them.
  const others = await run(['git', '-C', root, 'ls-files', '--others', '--exclude-standard'])
  const untracked = others.stdout.split('\n').filter(p => p && !IGNORED.test(p)).slice(0, 200)
  if (untracked.length > 0) {
    const wc = await run(['wc', '-l', '--', ...untracked.map(p => `${root}/${p}`)])
    for (const line of wc.stdout.split('\n')) {
      const m = /^\s*(\d+)\s+(.+)$/.exec(line)
      const path = m?.[2]
      if (m && path && path !== 'total') count(path.slice(root.length + 1), Number(m[1]), 0, true)
    }
  }
  return { stats, root }
}

function overBudget(s: Stats, b: Budget): string[] {
  const over: string[] = []
  if (s.added > b.maxAddedLines) over.push(`+${s.added} lines (budget ${b.maxAddedLines})`)
  if (s.newFiles > b.maxNewFiles) over.push(`${s.newFiles} new files (budget ${b.maxNewFiles})`)
  const source = s.added - s.testAdded
  if (s.testAdded >= MIN_TEST_LINES_FOR_RATIO && s.testAdded > b.maxTestRatio * Math.max(source, 1)) {
    over.push(`${s.testAdded} test lines for ${source} source lines (budget ${b.maxTestRatio}:1)`)
  }
  return over
}

async function check($: Dollar) {
  const run: Run = argv => $.process.run(argv, { timeoutMs: 5000 })
  const found = await measure(run)
  if (!found) return undefined
  let budget = DEFAULTS
  try {
    const text = await $.fs.read(`${found.root}/.claude/diff-budget.json`)
    if (typeof text === 'string') budget = { ...DEFAULTS, ...(JSON.parse(text) as Partial<Budget>) }
  } catch {
    // No file, or not JSON: the defaults stand.
  }
  return { over: overBudget(found.stats, budget), stats: found.stats }
}

export const register: Register = on => {
  // The diff already refused once; a second commit of the same diff is the answer "it stays".
  let refused = ''

  on('turn.complete', async ($, e, next) => {
    const done = await next(e)
    if ('agentId' in e && e.agentId !== undefined) return done
    const found = await check($)
    if (!found || found.over.length === 0) return done
    return { ...done, text: `diff-budget: uncommitted diff is over budget: ${found.over.join('; ')}. /simplify reviews it.` }
  }).catch(($, e, next) => next(e))

  on('tool.call', { tool: 'Bash' }, async ($, e, next) => {
    if (!COMMIT.test(e.command)) return next(e)
    const found = await check($)
    if (!found || found.over.length === 0) return next(e)
    const key = `${found.stats.added}/${found.stats.removed}/${found.stats.newFiles}/${found.stats.testAdded}`
    if (key === refused) return next(e)
    refused = key
    return {
      deny:
        `diff-budget: this commit is over the size budget: ${found.over.join('; ')}. ` +
        `Before committing, remove what the task did not need (dead code, speculative options, ` +
        `tests that repeat another test's behaviour), or split it. If the size is warranted, ` +
        `say why in one line and run the same commit again: it will go through.`,
    }
  }).catch(($, e, next) => next(e))
}
