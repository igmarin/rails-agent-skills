# Personal Evaluations Framework

This directory contains open example evaluation scenarios for measuring the effectiveness of the skills and workflows in this repository.

These scenarios are the source of truth for the custom evaluator. The XML context builder includes only the target `SKILL.md`; it does not follow links or load sibling files or assets. Add any scenario-specific input to `task.md` or provide it separately to the evaluator.

Repo fixtures (models, specs, `Gemfile.lock`, `config/ci.rb`) live at the scenario root, at the path the task uses: skill-bench copies the whole scenario folder, except `.git`, as both agents' working directory. Do not use `source/` (it lands at `source/...` and may be inlined for the context agent only) or `.git/` (never copied). The judge sees only the final answer and the diff, so write criteria the answer or diff can show; the bench is single-turn and refuses commands.

Scenarios that target skills in `ruby-core-skills` (`create-service-object`, `model-domain`) live in that repo's `personal-evals/`.

The root `evals/` directory is reserved for generated Tessl staging output. Do not commit files under root `evals/`; generating that directory changes what Tessl runs for this repository.

## The Goal: Measuring "Lift"

Every evaluation is designed to be run in two modes:
1.  **Baseline:** Raw LLM with no repository context.
2.  **With Context:** LLM provided with the XML context bundle for the relevant skill or workflow.

The goal is to prove that our skills provide a significant improvement over the base model's default behavior.

## Scenario Structure

Each evaluation lives in its own directory (e.g., `skill-create-service-object/`) and must contain:

### 1. `task.md` (The Prompt)
A complex, representative scenario that forces the agent to use the skill's specific instructions.
- **Complexity:** Avoid simple tasks. Give the agent "messy" code to refactor or complex requirements to implement.
- **Context:** Provide enough background info to make the task realistic.

### 2. `criteria.json` (The Rubric)
A weighted checklist that evaluates adherence to our **strict conventions** and **hard-gates**.
- **Focus:** Don't just evaluate if the code works. Evaluate *how* it was built.
- **Convention over generic:** Reward specific naming, structure, and documentation requirements defined in the skill.
- **Weighted Scores:** Assign higher points to non-negotiable hard-gates.

### 3. `metadata.json` (The Target Contract)

Every scenario must include metadata that follows `personal-evals/schema.json`. Use it to declare the target skill, persona, or workflow, the XML context mode, and whether companion resources must be provided separately.

```json
{
  "id": "time-dependent-specs-and-example-naming",
  "target_type": "skill",
  "target_name": "rails-baseline",
  "context_mode": "skill_bundle_xml",
  "requires_companion_resources": false,
  "criteria_version": "2.0"
}
```

## XML Context Bundle

The builder emits the target `SKILL.md` as the primary XML document. It does not automatically include companion resources:

- Linked docs, examples, and files under `assets/` are not loaded.
- `requires_companion_resources` is `true` only when the evaluator supplies those materials separately; the context builder does not.
- When true, list each repository-relative file in `companion_resources`. List separately delegated `SKILL.md` files in `skill_dependencies`; that list is independent of the companion-resource flag.
- The XML builder emits only the primary target. The evaluation setup must supply each listed resource and dependency as separate context inputs.

Generate a bundle for inspection:

```bash
ruby scripts/eval_context_builder.rb skills/rails-engine
ruby scripts/eval_context_builder.rb skills/rails-baseline
```

## Best Practices

- **Read-Only:** These scenarios are for evaluation only. Do not "fix" the provided messy code in the `task.md` inputs.
- **Representative:** Scenarios should mimic the actual work a Senior Rails Engineer would do.
- **Isolation:** Each folder should test exactly one skill or workflow.
- **Tessl isolation:** Keep `personal-evals/` independent from the `evals/` Tessl scenario source.

## Running Evaluations

Use the custom evaluator to execute these scenarios. Run repository checks before committing eval changes:

```bash
bash scripts/validate-evals.sh
```
