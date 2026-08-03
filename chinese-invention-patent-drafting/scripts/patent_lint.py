#!/usr/bin/env python3
"""Perform deterministic structural checks on a Chinese patent Markdown/text draft."""

from __future__ import annotations

import re
import sys
from pathlib import Path


REQUIRED_SECTIONS = ("技术领域", "背景技术", "发明内容", "具体实施方式")
VAGUE_TERMS = ("等", "适当", "较高", "智能地", "最优", "显著提高")


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: patent_lint.py <draft.md|draft.txt>")
        return 2

    path = Path(sys.argv[1])
    text = path.read_text(encoding="utf-8-sig")
    warnings: list[str] = []

    for section in REQUIRED_SECTIONS:
        if section not in text:
            warnings.append(f"缺少说明书章节：{section}")

    claims = re.findall(r"(?m)^\s*(\d+)[\.、]\s*(.+?)(?=^\s*\d+[\.、]|\Z)", text, re.S)
    if not claims:
        warnings.append("未识别到以数字开头的权利要求。")
    else:
        numbers = [int(number) for number, _ in claims]
        expected = list(range(1, len(numbers) + 1))
        if numbers != expected:
            warnings.append(f"权利要求编号不连续：{numbers}")

        for number, body in claims:
            current = int(number)
            refs = [int(value) for value in re.findall(r"权利要求\s*(\d+)", body)]
            for ref in refs:
                if ref >= current:
                    warnings.append(f"权利要求{current}引用了自身或后项权利要求{ref}。")
            if current > 1 and not refs:
                warnings.append(f"权利要求{current}未识别到引用基础；确认其是否为另一独立权利要求。")

    for term in VAGUE_TERMS:
        count = len(re.findall(re.escape(term), text))
        if count:
            warnings.append(f"模糊或效果性用语“{term}”出现{count}次，请逐项确认边界或依据。")

    if "本发明" in text and "本申请" in text:
        warnings.append("“本发明”和“本申请”混用，请统一叙述主体。")

    if warnings:
        print(f"发现 {len(warnings)} 项检查提示：")
        for index, warning in enumerate(warnings, 1):
            print(f"{index}. {warning}")
        return 1

    print("未发现结构性检查问题。仍需人工审查保护范围、支持性和创造性。")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
