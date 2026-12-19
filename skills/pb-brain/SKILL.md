---
name: pb-brain
description: Search the PersonalBrain external knowledge base before answering technical, interview, project, or past-decision questions. Use whenever the user asks about AI knowledge points, course code, tech choices, interview answers, resume project details, or past DSH pitfalls and decisions.
---

# pb-brain —— 外脑（PersonalBrain）检索技能

## 适用场景

当用户询问以下任一类问题时，**必须先查外脑再作答**：
AI 知识点 / 课程代码 / 技术选型 / 面试题与话术口径 / 简历项目细节 / 过往 DSH 踩坑与决策。

## 标准检索命令

```bash
# 快速检索（默认，秒回）
D:/python-envs/pb-bge/Scripts/python.exe -X utf8 D:/DSH-Kit/src/pb/search_cli.py "关键词" --top 3

# 高准度精排（对排序要求高时加，CPU 推理约 20-30 秒）
D:/python-envs/pb-bge/Scripts/python.exe -X utf8 D:/DSH-Kit/src/pb/search_cli.py "关键词" --top 3 --rerank

# 按卡名/文件名限定
D:/python-envs/pb-bge/Scripts/python.exe -X utf8 D:/DSH-Kit/src/pb/search_cli.py "关键词" --note 卡名关键词
```

## 读取规范

- 命中卡片后，如需完整内容：直接读取命令输出中给出的 `D:/DSH-Kit/knowledge/...` 原文件。
- **两跳规则**：如果命中的卡是"索引卡/目录卡"，且指向 `D:/黑马资料_*` 的原讲义或 `.py` 源码——需要写代码或深挖实现细节时，**必须顺着 [源: ...] 路径去读原文件**，不许只靠卡片上那两行摘要猜。
- 禁止脱离原文编造数字、版本号或参数；卡内 [源: ...] 即唯一依据。

## 诚实兜底

- 检索不到或没有对应依据时，直接告诉用户"外脑知识库未命中"，不许瞎编。
- 结论与卡内口径冲突时，以卡内 [源:] 原文为准，并登记冲突。
