#!/bin/sh
# 比べる構成を、公開されているリポジトリから取ってきて configs/ に組み立てる。
#
#   sh fetch.sh
#
# 取ってくるもの（コミットを固定している。passk には同梱しない）:
#   superpowers  https://github.com/obra/superpowers                 v7.0.2  MIT
#   karpathy     https://github.com/multica-ai/andrej-karpathy-skills        README に MIT とある（LICENSE ファイルはない）
#   mattpocock   https://github.com/mattpocock/skills                        MIT
#
# 何も導入しない。git で取得して、ファイルを写すだけ。
set -eu

here=$(cd "$(dirname "$0")" && pwd)
src="$here/.sources"
out="$here/configs"

# fetch <名前> <URL> <コミット>
fetch() {
	if [ ! -d "$src/$1/.git" ]; then
		mkdir -p "$src/$1"
		git -C "$src/$1" init -q
		git -C "$src/$1" remote add origin "$2"
	fi
	git -C "$src/$1" fetch -q --depth 1 origin "$3"
	git -C "$src/$1" checkout -q --detach FETCH_HEAD
}

fetch superpowers https://github.com/obra/superpowers.git 22f0b463e7a5e579904dd6211a520321035526f7
fetch karpathy https://github.com/multica-ai/andrej-karpathy-skills.git 2c606141936f1eeef17fa3043a72095b4765b9c2
fetch mattpocock https://github.com/mattpocock/skills.git 1fffdf0c54d934d4cde43044cdf7477ec5284dfd

rm -rf "$out"
mkdir -p "$out/karpathy" "$out/superpowers" "$out/mattpocock/skills"

# karpathy: CLAUDE.md を1つ（65 行）。
cp "$src/karpathy/CLAUDE.md" "$out/karpathy/CLAUDE.md"

# superpowers: スキルを全部。プラグインの SessionStart フックは持ち込めないので、
# フックが毎回差し込む文面（hooks/session-start と同じ包み方）を CLAUDE.md にして持ち込む。
# プラグインとして入れたときとの違い：スキルの名前に "superpowers:" が付かない。
cp -R "$src/superpowers/skills" "$out/superpowers/skills"
{
	printf '<EXTREMELY_IMPORTANT>\nYou have superpowers.\n\n'
	printf "**Below is the full content of your 'superpowers:using-superpowers' skill - your introduction to using skills. For all other skills, use the 'Skill' tool:**\n\n"
	cat "$src/superpowers/skills/using-superpowers/SKILL.md"
	printf '</EXTREMELY_IMPORTANT>\n'
} >"$out/superpowers/CLAUDE.md"

# mattpocock: 不具合の修正に関係するスキルだけ。分類の階層（engineering/）は外す。
for skill in tdd diagnosing-bugs implement code-review codebase-design; do
	cp -R "$src/mattpocock/skills/engineering/$skill" "$out/mattpocock/skills/$skill"
done

echo "configs are ready under $out"
