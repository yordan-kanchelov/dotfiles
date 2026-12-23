**Unslop agent prose.** Use short sentences. When writing docs, READMEs, or skills, pair the `unslop` skill with [Sloptrim](https://github.com/seyedehsanhadi/sloptrim). Use `unslop` to revise prose, then run Sloptrim before the files leave the repo.

**Guard the context.** When subagents are available, delegate bulk exploration and reviews. Handle trivial tasks in the main thread. Give each agent a clear question, scope, relevant files, and constraints. For reviews, include the review base and spec. Ask for concise findings with file and line evidence and checks run. Keep summaries and decisions in the main thread. Leave bulk reads and logs with the subagents.

**Use the orchestrator you run in.** In T3 Code, run other agents and reviews with T3's own tools, and leave Herdr out unless the user asks for it. In Herdr, load the `herdr-agents` skill before you launch, prompt or review with another agent.
