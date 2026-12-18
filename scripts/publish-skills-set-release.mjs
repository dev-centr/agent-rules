#!/usr/bin/env node
/**
 * Publish GitHub Releases for `skills-set/YYYY.MM.DD[.N]` tags in dev-centr/agent-rules.
 * Zero external dependencies (Node 20+ built-ins + global fetch).
 */

import { execFileSync } from 'node:child_process';
import { setTimeout as delay } from 'node:timers/promises';

function parseArgs(argv) {
  const opts = {
    repo: '',
    tag: '',
    latestTag: false,
    backfill: false,
    retroactive: false,
    markLatest: 'auto',
    delayMs: null,
    dryRun: false,
  };

  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    switch (arg) {
      case '--repo':
        opts.repo = argv[++i] ?? '';
        break;
      case '--tag':
        opts.tag = argv[++i] ?? '';
        break;
      case '--latest-tag':
        opts.latestTag = true;
        break;
      case '--backfill':
        opts.backfill = true;
        break;
      case '--retroactive':
        opts.retroactive = true;
        break;
      case '--mark-latest':
        opts.markLatest = argv[++i] ?? 'auto';
        break;
      case '--delay-ms':
        opts.delayMs = Number(argv[++i]);
        break;
      case '--dry-run':
        opts.dryRun = true;
        break;
      case '--help':
      case '-h':
        printHelp();
        process.exit(0);
        break;
      default:
        throw new Error(`Unknown argument: ${arg}`);
    }
  }

  if (!['auto', 'true', 'false'].includes(opts.markLatest)) {
    throw new Error(`Invalid --mark-latest value: ${opts.markLatest} (expected auto|true|false)`);
  }

  const modeCount = [Boolean(opts.tag), opts.latestTag, opts.backfill].filter(Boolean).length;
  if (modeCount !== 1) {
    throw new Error('Specify exactly one of --tag <name>, --latest-tag, or --backfill.');
  }

  if (opts.backfill) {
    opts.retroactive = true;
    if (opts.delayMs === null || Number.isNaN(opts.delayMs)) {
      opts.delayMs = 1500;
    }
  } else if (opts.delayMs === null || Number.isNaN(opts.delayMs)) {
    opts.delayMs = 0;
  }

  return opts;
}

function printHelp() {
  console.log(`Usage: node scripts/publish-skills-set-release.mjs [options]

Options:
  --repo <owner/name>          Target GitHub repository (inferred if omitted)
  --tag <tagName>              Publish a single skills-set/* tag
  --latest-tag                 Publish the newest skills-set/* tag
  --backfill                   Publish all skills-set/* tags oldest -> newest
  --retroactive                Add retroactive original-tag-date callout to body
  --mark-latest <auto|true|false>
                               Control make_latest flag (default: auto)
  --delay-ms <ms>              Delay between created releases (default: 1500 for --backfill, 0 otherwise)
  --dry-run                    Print summary and sample payloads without calling GitHub API
`);
}

function git(args) {
  return execFileSync('git', args, { encoding: 'utf8', maxBuffer: 16 * 1024 * 1024 });
}

function inferRepo() {
  if (process.env.GITHUB_REPOSITORY) {
    return process.env.GITHUB_REPOSITORY.trim();
  }
  try {
    const url = git(['remote', 'get-url', 'origin']).trim();
    const match = url.match(/github\.com[:/]([^/]+\/[^/.]+?)(?:\.git)?$/i);
    if (match) return match[1];
  } catch {
    // Fall back to canonical repo
  }
  return 'dev-centr/agent-rules';
}

function parseCalVerTuple(tagName) {
  const m = tagName.match(/^skills-set\/(\d{4})\.(\d{2})\.(\d{2})(?:\.(\d+))?$/);
  if (!m) return null;
  return [Number(m[1]), Number(m[2]), Number(m[3]), m[4] ? Number(m[4]) : 0];
}

function compareCalVer(a, b) {
  if (a.tuple && b.tuple) {
    for (let i = 0; i < 4; i += 1) {
      if (a.tuple[i] !== b.tuple[i]) return a.tuple[i] - b.tuple[i];
    }
    return 0;
  }
  if (a.tuple) return 1;
  if (b.tuple) return -1;
  return a.creatorDateIso.localeCompare(b.creatorDateIso) || a.name.localeCompare(b.name);
}

function loadSkillsSetTags() {
  const raw = git([
    'for-each-ref',
    '--format=%(refname:short)%09%(objecttype)%09%(creatordate:iso-strict)%09%(*objectname)%09%(objectname)%09%(contents:subject)',
    'refs/tags/skills-set/*',
  ]);

  const tags = [];
  for (const line of raw.split(/\r?\n/)) {
    if (!line.trim()) continue;
    const parts = line.split('\t');
    const name = parts[0] ?? '';
    const objectType = parts[1] ?? '';
    const creatorDateIso = parts[2] ?? '';
    const peeledSha = parts[3] ?? '';
    const objectSha = parts[4] ?? '';
    const subject = parts.slice(5).join('\t').trim();

    const commitSha = objectType === 'tag' ? peeledSha : objectSha;
    let annotationBody = '';
    if (objectType === 'tag') {
      annotationBody = git(['for-each-ref', '--format=%(contents:body)', `refs/tags/${name}`]).trim();
    }

    tags.push({
      name,
      objectType,
      creatorDateIso,
      dateYmd: creatorDateIso.slice(0, 10),
      commitSha,
      shortSha: commitSha.slice(0, 7),
      subject,
      annotationBody,
      tuple: parseCalVerTuple(name),
    });
  }

  tags.sort(compareCalVer);
  return tags;
}

function unwrapOuterParens(text) {
  if (!text.startsWith('(') || !text.endsWith(')')) return text;
  let depth = 0;
  for (let i = 0; i < text.length; i += 1) {
    const ch = text[i];
    if (ch === '(') depth += 1;
    else if (ch === ')') depth -= 1;
    if (depth === 0 && i < text.length - 1) {
      return text;
    }
  }
  return depth === 0 ? text.slice(1, -1).trim() : text;
}

function formatTitle(tagName, subject) {
  let rest = (subject ?? '').trim();
  rest = rest.replace(/^skills\/rules\s+set\b/i, '').trim();
  rest = rest.replace(/^skills-set\/\d{4}\.\d{2}\.\d{2}(?:\.\d+)?\b/i, '').trim();
  rest = rest.replace(/^\d{4}\.\d{2}\.\d{2}(?:\.\d+)?\b/, '').trim();
  rest = rest.replace(/^[—–\-:\s]+/, '').trim();
  rest = unwrapOuterParens(rest);
  return rest ? `${tagName} — ${rest}` : tagName;
}

function collectCommits(tagName, prevTagName) {
  const range = prevTagName ? `${prevTagName}..${tagName}` : tagName;
  let raw = git(['log', '--no-merges', '--format=%h%x09%s', range]);
  if (!raw.trim()) {
    raw = git(['log', '--format=%h%x09%s', range]);
  }
  const commits = [];
  for (const line of raw.split(/\r?\n/)) {
    if (!line.trim()) continue;
    const tabIdx = line.indexOf('\t');
    if (tabIdx === -1) continue;
    commits.push({
      sha: line.slice(0, tabIdx),
      subject: line.slice(tabIdx + 1),
    });
  }
  return commits;
}

function formatBody({ repo, tag, prevTag, commits, retroactive }) {
  const lines = [];

  if (retroactive) {
    lines.push(
      `> **Retroactive GitHub Release** — originally tagged \`${tag.dateYmd}\` (commit \`${tag.shortSha}\`). GitHub's Releases API does not support backdating \`published_at\`, so releases were backfilled in chronological order to preserve timeline sorting.`,
    );
  } else {
    lines.push(`**Tagged:** \`${tag.dateYmd}\` · **Commit:** \`${tag.shortSha}\``);
  }

  if (tag.annotationBody) {
    lines.push('');
    lines.push(tag.annotationBody);
  }

  const maxBullets = 40;
  const shown = commits.slice(0, maxBullets);
  const sinceText = prevTag ? ` since \`${prevTag.name}\`` : '';
  lines.push('');
  lines.push(`### Changes (${commits.length} commit${commits.length === 1 ? '' : 's'}${sinceText})`);
  lines.push('');

  if (shown.length === 0) {
    lines.push('- No additional commits beyond the previous milestone tag.');
  } else {
    for (const c of shown) {
      lines.push(`- ${c.subject} (\`${c.sha}\`)`);
    }
    if (commits.length > maxBullets) {
      lines.push(`- _...and ${commits.length - maxBullets} more commits; see the full diff below._`);
    }
  }

  lines.push('');
  if (prevTag) {
    lines.push(`**Full diff:** https://github.com/${repo}/compare/${prevTag.name}...${tag.name}`);
  }
  lines.push(`**Changelog:** https://docs.devcentr.org/tools/agent-rules/changelog/`);
  lines.push(
    `**Staying up to date:** Live clones run skill \`sync-agent-rules\` (pre-pull review via \`rules-supply-chain-guard\`). Non-clone consumers can compare their label against [\`releases/latest\`](https://github.com/${repo}/releases/latest).`,
  );

  return lines.join('\n');
}

function resolveToken() {
  if (process.env.GITHUB_TOKEN) return process.env.GITHUB_TOKEN.trim();
  if (process.env.GH_TOKEN) return process.env.GH_TOKEN.trim();
  try {
    const tok = execFileSync('gh', ['auth', 'token'], { encoding: 'utf8' }).trim();
    if (tok) return tok;
  } catch {
    // handled below
  }
  throw new Error('No GitHub token found. Set GITHUB_TOKEN / GH_TOKEN or sign in with gh auth login.');
}

function apiHeaders(token, repo = 'dev-centr/agent-rules') {
  return {
    Accept: 'application/vnd.github+json',
    Authorization: `Bearer ${token}`,
    'X-GitHub-Api-Version': '2022-11-28',
    'User-Agent': `${repo.replace('/', '-')}-release`,
    'Content-Type': 'application/json',
  };
}

async function listExistingReleaseTags(repo, token) {
  const existing = new Set();
  for (let page = 1; ; page += 1) {
    const url = `https://api.github.com/repos/${repo}/releases?per_page=100&page=${page}`;
    const res = await fetch(url, { headers: apiHeaders(token, repo) });
    if (!res.ok) {
      const text = await res.text();
      throw new Error(`GET ${url} failed (${res.status}): ${text}`);
    }
    const items = await res.json();
    if (!Array.isArray(items) || items.length === 0) break;
    for (const item of items) {
      if (item.tag_name) existing.add(item.tag_name);
    }
    if (items.length < 100) break;
  }
  return existing;
}

async function createReleaseWithRetry(repo, token, payload) {
  const url = `https://api.github.com/repos/${repo}/releases`;
  const fallbackBackoffs = [5000, 15000, 30000];

  for (let attempt = 0; attempt <= fallbackBackoffs.length; attempt += 1) {
    const res = await fetch(url, {
      method: 'POST',
      headers: apiHeaders(token, repo),
      body: JSON.stringify(payload),
    });

    if (res.ok) {
      return await res.json();
    }

    const bodyText = await res.text();
    const isRateLimit = res.status === 429 || (res.status === 403 && /rate limit|secondary/i.test(bodyText));
    if (isRateLimit && attempt < fallbackBackoffs.length) {
      const retryAfterSec = Number(res.headers.get('retry-after'));
      const waitMs = Number.isFinite(retryAfterSec) && retryAfterSec > 0
        ? retryAfterSec * 1000
        : fallbackBackoffs[attempt];
      console.warn(`Rate-limited creating ${payload.tag_name} (${res.status}); waiting ${waitMs}ms...`);
      await delay(waitMs);
      continue;
    }

    throw new Error(`POST ${url} for ${payload.tag_name} failed (${res.status}): ${bodyText}`);
  }
}

async function main() {
  const opts = parseArgs(process.argv.slice(2));
  const repo = opts.repo || inferRepo();
  const allTags = loadSkillsSetTags();

  if (allTags.length === 0) {
    throw new Error('No local skills-set/* tags found.');
  }

  const newestTag = allTags[allTags.length - 1];
  let targets;

  if (opts.backfill) {
    targets = allTags;
  } else if (opts.latestTag) {
    targets = [newestTag];
  } else {
    const found = allTags.find((t) => t.name === opts.tag);
    if (!found) {
      throw new Error(`Tag not found locally under refs/tags/skills-set/*: ${opts.tag}`);
    }
    targets = [found];
  }

  const payloads = targets.map((tag) => {
    const idx = allTags.findIndex((t) => t.name === tag.name);
    const prevTag = idx > 0 ? allTags[idx - 1] : null;
    const commits = collectCommits(tag.name, prevTag?.name ?? null);
    const makeLatest = opts.markLatest === 'auto'
      ? (tag.name === newestTag.name ? 'true' : 'false')
      : opts.markLatest;

    return {
      tag,
      payload: {
        tag_name: tag.name,
        name: formatTitle(tag.name, tag.subject),
        body: formatBody({
          repo,
          tag,
          prevTag,
          commits,
          retroactive: opts.retroactive,
        }),
        draft: false,
        prerelease: false,
        make_latest: makeLatest,
      },
    };
  });

  if (opts.dryRun) {
    console.log(`[dry-run] repo=${repo} targets=${payloads.length} newest=${newestTag.name}`);
    for (const { tag, payload } of payloads) {
      console.log(
        `  ${tag.name} (${tag.objectType}, ${tag.dateYmd}, ${tag.shortSha}, make_latest=${payload.make_latest}) -> "${payload.name}"`,
      );
    }
    const sampleIndices = payloads.length > 2
      ? [0, payloads.length - 1]
      : payloads.map((_, i) => i);
    for (const idx of sampleIndices) {
      console.log(`\n--- Sample payload [${idx + 1}/${payloads.length}]: ${payloads[idx].tag.name} ---`);
      console.log(JSON.stringify(payloads[idx].payload, null, 2));
    }
    return;
  }

  const token = resolveToken();
  const existingTags = await listExistingReleaseTags(repo, token);

  let created = 0;
  let skipped = 0;

  for (let i = 0; i < payloads.length; i += 1) {
    const { tag, payload } = payloads[i];

    if (existingTags.has(tag.name)) {
      console.log(`skip (already published): ${tag.name}`);
      skipped += 1;
      continue;
    }

    // Verify tag resolves locally before calling GitHub
    git(['rev-parse', '--verify', `refs/tags/${tag.name}`]);

    const release = await createReleaseWithRetry(repo, token, payload);
    created += 1;
    console.log(`created: ${tag.name} (make_latest=${payload.make_latest}) -> ${release.html_url}`);

    if (opts.backfill && opts.delayMs > 0 && i < payloads.length - 1) {
      await delay(opts.delayMs);
    }
  }

  console.log(`Done: created=${created}, skipped=${skipped}, repo=${repo}`);
}

main().catch((err) => {
  console.error(err instanceof Error ? err.message : String(err));
  process.exit(1);
});
