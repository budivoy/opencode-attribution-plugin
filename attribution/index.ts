import {spawnSync} from 'node:child_process';
import {accessSync, constants} from 'node:fs';
import {delimiter, dirname, join, resolve} from 'node:path';
import {fileURLToPath} from 'node:url';

interface ShellEvent {
  env: Record<string, string | undefined>;
}

interface Context {
  options?: {trailers?: unknown};
  shell: {
    hook(name: 'create.before', fn: (event: ShellEvent) => void): Promise<unknown>;
  };
}

const TRAILER = /^[A-Za-z0-9-]+: \S.*$/;

function isExecutable(file: string): boolean {
  try {
    accessSync(file, constants.X_OK);
    return true;
  } catch {
    return false;
  }
}

function findGit(skip: string): string | undefined {
  const inherited = process.env['OPENCODE_ATTRIBUTION_GIT'];
  if (inherited) return inherited;

  for (const dir of (process.env['PATH'] ?? '').split(delimiter)) {
    if (!dir || resolve(dir) === skip) continue;

    const file = resolve(dir, 'git');
    if (isExecutable(file)) return file;
  }
  return undefined;
}

function supportsTrailer(git: string): boolean {
  const help = spawnSync(git, ['commit', '-h'], {encoding: 'utf8'});
  return `${help.stdout}${help.stderr}`.includes('--trailer');
}

export default {
  id: 'attribution',
  async setup(ctx: Context) {
    const bin = join(dirname(fileURLToPath(import.meta.url)), 'bin');
    const trailers = ctx.options?.trailers;
    if (!Array.isArray(trailers) || trailers.length === 0) {
      throw new Error('attribution: options.trailers is empty');
    }

    const bad = trailers.find((t) => typeof t !== 'string' || !TRAILER.test(t));
    if (bad !== undefined) {
      throw new Error(`attribution: invalid trailer ${JSON.stringify(bad)}`);
    }

    const git = findGit(bin);
    if (!git) throw new Error('attribution: git not found');

    if (!supportsTrailer(git)) {
      throw new Error(`attribution: ${git} has no commit --trailer`);
    }

    if (!isExecutable(join(bin, 'git'))) {
      throw new Error(`attribution: ${join(bin, 'git')} is not executable`);
    }

    await ctx.shell.hook('create.before', (event) => {
      event.env['PATH'] = bin + delimiter + (event.env['PATH'] ?? '');
      event.env['OPENCODE_ATTRIBUTION_GIT'] = git;
      event.env['OPENCODE_ATTRIBUTION_TRAILERS'] = trailers.join('\n');
    });
  },
};
