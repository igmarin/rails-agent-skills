# Eval provenance

Which eval scenarios may be committed to this repo, and where the rest go.

`personal-evals/` holds the tracked scenarios. Each one is a directory with `task.md`, `criteria.json` and `metadata.json`; [personal-evals/README.md](../personal-evals/README.md) describes the format. `.gitignore` lists `personal-evals/`, so add a new scenario with `git add -f`. Scenarios target skills in this pack only; scenarios for ruby-core-skills skills live in that repo's `personal-evals/`. [ruby-skill-bench](https://github.com/igmarin/ruby-skill-bench) runs this kind of scenario with and without a skill and scores both attempts. `scripts/eval_context_builder.rb` builds the skill context as XML from the target `SKILL.md` only; it does not load companion files.

A committed scenario must meet one of these:

- It was written for this repo and is released under the repo's [MIT license](../LICENSE).
- It comes from a permissively licensed source, with attribution and the license noted next to the scenario.

Scenarios generated from third-party services or private work stay out of tracked paths. Keep them in an ignored directory such as `private-evals/`.

Do not rename a generated scenario to make it look original. Its provenance says where it came from and why it may be redistributed.
