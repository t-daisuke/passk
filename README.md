# passk

コーディングエージェントに同じ課題を繰り返し解かせて、pass@k の表を出す CLI。

```console
$ passk run protocol.yml --baseline stock
model/config    pass@1   95% range   vs stock       pass@3   est. cost   time/trial   skill use
haiku/stock      100%     44-100%       -            100%     $ 0.01       10s              -
haiku/mine       100%     44-100%      +0 unclear    100%     $ 0.01       12s            3/3
```

- モデル、CLAUDE.md、スキルの違いを、同じ課題・同じ回数で比べる
- 採点は、課題に付いているテストがする
- エージェントは Claude Code（サブスクリプションの利用枠で動かす）
- 課題は Docker のコンテナの中で、[Harbor](https://github.com/harbor-framework/harbor) が動かす

上の表は、`examples/own-skill` を実際に流した出力（2026-12-13、passk 0.0.1、Claude Code 2.1.346、`claude-haiku-5-5`）。

ベータ版（v0.0.1）。いま配っているのはバイナリだけ。ソースコードは後に公開する予定。コマンドとファイルの形式は変わることがある。

## Install

```console
$ brew install t-daisuke/tap/passk
```

Homebrew を使わない場合（`~/.local/bin` に置く。`PASSK_INSTALL_DIR` で変更）：

```console
$ curl -fsSL https://raw.githubusercontent.com/t-daisuke/passk/main/install.sh | sh
```

または [Releases](https://github.com/t-daisuke/passk/releases) から `passk_<os>_<arch>.tar.gz` を取得して、`passk` を PATH に置く。

## Requirements

`show`・`list`・`tasks`・`uninstall` は、何も要らない。`check` と `run` には次が要る。

- Docker（macOS は [colima](https://github.com/abiosoft/colima) か Docker Desktop）
- Harbor 0.22 以上：`uv tool install 'harbor>=0.22'`
- Claude のサブスクリプションのトークン

```console
$ claude setup-token
$ mkdir -p ~/.config/passk && chmod 700 ~/.config/passk
$ (umask 077; cat > ~/.config/passk/token)     # トークンを貼って、Enter、Ctrl+D
```

環境変数 `CLAUDE_CODE_OAUTH_TOKEN` でもよい。`ANTHROPIC_API_KEY` など、従量課金に切り替わる変数があると始めない。

サブスクリプションの利用は、Anthropic の利用規約に従う。passk での使い方が規約に合うかは、利用者が自分で確かめること。

## Quick Start

```console
$ git clone --depth 1 https://github.com/t-daisuke/passk && cd passk
```

課題を 1 つ、haiku に 3 回解かせる：

```console
$ cd examples/own-tasks
$ sh build.sh                 # 課題のイメージを作る（初回だけ）
$ passk check protocol.yml    # 始められるかを確かめる。モデルは呼ばない
$ passk run protocol.yml      # 流す。利用枠を使う
$ passk show                  # 保存した結果をもう一度表示する
```

自分で書いたスキルを持ち込んで、素の Claude Code と比べる：

```console
$ cd ../own-skill
$ passk run protocol.yml --baseline stock
```

公開されているスキル集と比べる：

```console
$ cd ../compare-configs
$ sh fetch.sh                 # 比べる構成を取得する（コミットを固定）
$ passk run fix-slug.yml --baseline stock
```

## Usage

| コマンド | すること |
|---|---|
| `passk run <protocol.yml>` | 試行を流し、表を出し、結果を保存する |
| `passk check <protocol.yml>` | `run` を始められるかを確かめる。モデルは呼ばない |
| `passk show [result-dir]` | 保存した結果を、課題ごとの内訳つきで表示する |
| `passk list` | 保存した結果の一覧 |
| `passk tasks <path>` | 課題の一覧。`--check` で、課題のファイルを確かめる |
| `passk uninstall` | passk がこの機械に残したものを消す |
| `passk version` | 版 |

フラグは、各コマンドの `--help` に出る。

### protocol.yml

```yaml
benchmark:
  name: harbor-tasks                  # 自分の課題。SWE-bench Pro なら swe-bench-pro-v2
  path: tasks                         # 課題のある場所
tasks:                                # 課題の ID
  - fix-slug
trials: 3                             # 1 つの課題を何回解かせるか
agent: claude-code
models:                               # 表示名: モデル ID
  haiku: claude-haiku-5-5
configs:                              # 省略可。書くと、モデル × 構成が表の 1 行になる
  stock:                              # 何も持ち込まない
  mine: config                        # ~/.claude に当たるディレクトリ
settings:
  parallel: 3                         # 同時に走らせる試行の数。1〜3
```

### run のフラグ

| フラグ | 意味 |
|---|---|
| `--baseline <name>` | ほかの行を name の行と比べる。表に `vs <name>` の列が入る |
| `--fail-worse` | `--baseline` の行より下と言える行があれば、終了コード 3 |
| `--fail-under <percent>` | pass@1 が percent を下回る行があれば、終了コード 3 |
| `--json` | 表の代わりに、結果の JSON を 1 つ書く（`show` にもある） |
| `--no-save` | 保存しない |
| `--results-dir <dir>` | 保存先を変える（既定は `protocol.yml` の隣の `results/`） |
| `--no-sanity-check` | 採点の確かめを省く |
| `--keep-work` | 作業ディレクトリを残す |

### 終了コード

| コード | 意味 |
|---|---|
| 0 | 予定した試行をすべて終えた（合格率は問わない） |
| 1 | 途中で終わった。そこまでの結果は表示・保存した |
| 2 | 始められなかった |
| 3 | 完走したが、`--fail-under` か `--fail-worse` の基準を通らなかった |
| 130 | Ctrl+C を 2 回押して、待たずに終えた |

```sh
passk check protocol.yml || exit 2
passk run protocol.yml --baseline stock --fail-worse --json > result.json
```

### 表の読み方

| 列 | 意味 |
|---|---|
| `pass@k` | k 回解かせて、1 回以上合格する割合 |
| `95% range` | pass@1 の 95% 信頼区間。3 回とも合格でも `44-100%` |
| `vs <name>` | 基準の行との差と判定。`better`・`worse`・`unclear` |
| `est. cost` | Claude Code が API の単価で見積もった額。請求額ではない |
| `skill use` | 持ち込んだスキルが 1 回以上呼ばれた試行の数 |

`unclear` は「同じ」ではなく、「この試行の数では言えない」。

## 自分の課題で測る

`passk check` が通る課題は、そのまま `passk run` で流せる。

```
tasks/
└── fix-slug/                    課題の ID（ディレクトリの名前）
    ├── task.toml                [environment] docker_image に、イメージの名前
    ├── instruction.md           エージェントに渡す指示
    ├── tests/test.sh            採点。エージェントには見せない
    ├── solution/solve.sh        正解を当てる手順
    └── environment/Dockerfile   FROM <イメージの名前>
```

| ファイル | 書くこと |
|---|---|
| `task.toml` | `docker_image` にイメージの名前。`[agent] timeout_sec` に 1 試行の制限時間 |
| `instruction.md` | 直してほしいこと。採点の中身は書かない |
| `tests/test.sh` | コンテナの中で動く。`tests/` は `/tests` に見える。合格なら `/logs/verifier/reward.txt` に `1`、不合格なら `0` |
| `solution/solve.sh` | コンテナの中で動く。`solution/` は `/solution` に見える。実行すると課題が解けた状態になる |
| イメージ | passk は作らない。直す前のコードを入れて、自分で `docker build` する |

`examples/own-tasks` を写して書き換えるのが早い。

```console
$ cp -R examples/own-tasks my-tasks && cd my-tasks
$ mv tasks/fix-slug tasks/my-task
```

1. `image/repo/` に直す前のコードを置く。`build.sh` のイメージの名前を変えて `sh build.sh`
2. `task.toml` の `docker_image` と `environment/Dockerfile` の `FROM` を、その名前にする
3. `instruction.md`・`tests/`・`solution/` を書き換える
4. `protocol.yml` の `tasks:` を `my-task` にする

```console
$ passk tasks tasks --check    # ファイルがそろっているか。何も実行しない
$ passk check protocol.yml     # 採点が動くか。正解は合格、何もしなければ不合格になること
$ passk run protocol.yml
```

| 出力 | 意味 | 直すところ |
|---|---|---|
| `my-task: tests/test.sh is missing` | ファイルが足りない | そのファイルを置く |
| `reference patch 0/1 pass` | 正解を当てても合格しない | `solution/solve.sh` か `tests/test.sh` |
| `empty patch 0/1 fail` | 何もしなくても合格する | `tests/test.sh` |
| `passk does not build images; build or pull <名前> first` | イメージがない | `docker build`。名前を `task.toml` と合わせる |
| `ready   3 trials would run` | 始められる | |

## 自分のスキルと CLAUDE.md を測る

`passk check` が通る構成は、そのまま `passk run` で流せる。

```
config/                       ~/.claude と同じ形
├── CLAUDE.md                 あれば持ち込む
└── skills/
    └── slug-rules/           スキルの名前（ディレクトリの名前）
        └── SKILL.md
```

```markdown
---
name: slug-rules
description: Rules for URL slugs. Use when writing or fixing code that turns a title into a URL slug.
---

（スキルの本文）
```

- 持ち込むのは、`CLAUDE.md` と、`SKILL.md` を持つ `skills/` 直下のディレクトリだけ。プラグイン、`settings.json`、フックは持ち込まない
- `name` はディレクトリの名前と同じにする。`skill use` はディレクトリの名前で数える
- `~/.claude` をそのまま指してもよい
- 構成のディレクトリは、Docker と共有されている場所（ホームの下）に置く

```yaml
configs:
  stock:                 # 素の Claude Code
  mine: config           # protocol.yml からの相対パス
```

実際に流した出力（2026-12-13、passk 0.0.1、Claude Code 2.1.346、Harbor 0.28.0、`claude-haiku-5-5`）：

```console
$ cd examples/own-skill
$ passk check protocol.yml
config  stock   nothing (the stock agent)
config  mine    skills: slug-rules
        (only CLAUDE.md and skills are carried: no plugins, no settings, no hooks)
6 trials (1 model x 2 configs x 1 task x 3 trials), parallel 3
sanity check  reference patch 1/1 pass, empty patch 1/1 fail
ready   6 trials would run (check ran no trial and saved nothing)

$ passk run protocol.yml --baseline stock
…
model/config    pass@1   95% range   vs stock       pass@3   est. cost   time/trial   skill use
haiku/stock      100%     44-100%       -            100%     $ 0.01       10s              -
haiku/mine       100%     44-100%      +0 unclear    100%     $ 0.01       12s            3/3

6 trials, 0 errors, 2m
saved   results/20261213-233445/
```

| 出力 | 意味 | 直すところ |
|---|---|---|
| `config  mine  skills: slug-rules` | このスキルを持ち込む | |
| `config` の行に、自分のスキルの名前がない | `SKILL.md` のないディレクトリは数えない | `skills/<名前>/SKILL.md` に置く |
| `nothing to carry in …` | `CLAUDE.md` もスキルもない | 構成のディレクトリの場所と形 |
| `Docker cannot see …/CLAUDE.md` | Docker と共有されていない場所にある | ホームの下に移す |
| `skill use 0/3` | 持ち込んだが、1 回も呼ばれていない | `description` |

## SWE-bench Pro の課題で測る

```console
$ git clone --depth 1 https://github.com/scaleapi/SWE-bench_Pro-os ~/src/SWE-bench_Pro-os
$ passk tasks ~/src/SWE-bench_Pro-os
$ passk tasks ~/src/SWE-bench_Pro-os --language go --sample 3 --ids    # protocol.yml に貼れる形
```

```yaml
benchmark:
  name: swe-bench-pro-v2
  path: ~/src/SWE-bench_Pro-os
```

課題のイメージは `linux/amd64`。手元では colima に CPU 8・メモリ 16GB を割り当てた。`--sample` は、いつ実行しても同じ課題を選ぶ。

課題のイメージは `linux/amd64` だけで、最初の実行のときに自動で取得する。Apple Silicon の Mac ではエミュレーションで動くので、遅く、課題によっては採点が通らない（流す前に `passk check` で確かめる）。

## Files

| 場所 | 中身 |
|---|---|
| `protocol.yml` の隣の `results/<日時>/` | 保存した結果（`run.json`、`trials.jsonl`） |
| `~/.cache/passk/claude-code/` | コンテナ用の Claude Code（約 300MB。arm64 の機械だけ） |
| `~/.cache/passk/saved-runs` | 保存した結果の場所の控え |
| `~/.config/passk/token` | トークン。自分で置く |
| 一時フォルダの `passk-harbor-*` | 作業ディレクトリ。`--keep-work` か異常終了のときに残る |

`XDG_CACHE_HOME`・`XDG_CONFIG_HOME` があれば、そちらを使う。

## Uninstall

バイナリを消す前に実行する。

```console
$ passk uninstall          # 消すものを並べる。何も消さない
$ passk uninstall --yes    # 消す
$ brew uninstall passk     # install.sh で入れた場合: rm ~/.local/bin/passk
```

- 消すのは、上の Files の表にあるものだけ。`--keep-results` で、結果は残す
- Docker のイメージは消さない（`docker image ls`、`docker image rm`）
- Harbor は `uv tool uninstall harbor`
- 先にバイナリを消した場合：`rm -rf ~/.cache/passk ~/.config/passk` と、`protocol.yml` の隣の `results/`

## Limitations

- 動かして確かめたのは、Apple Silicon の Mac（colima）だけ
- バイナリは 4 つ（macOS・Linux の arm64・amd64）。Apple Silicon の Mac で、Go のクロスコンパイル（cgo なし）で作った。Intel の Mac と Linux の機械では動かしていない
- 時間切れになった試行と、利用上限に達したときの動きは確かめていない

| 確かめた版 | |
|---|---|
| Claude Code | 2.1.346 |
| Harbor | 0.28.0 |
| Docker | 29.5.2（colima） |

## License

[MIT](LICENSE)。バイナリと `examples/` に付く。バイナリに入っているソフトウェアのライセンスは [THIRD_PARTY_LICENSES](THIRD_PARTY_LICENSES)。

いま配っているのはバイナリだけ。ソースコードは後に公開する予定。不具合や要望は [Issues](https://github.com/t-daisuke/passk/issues) へ。
