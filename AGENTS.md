# Repository Guidelines

## Project Structure & Module Organization

This repository coordinates SIPLE work; implementation code lives in the separate Front and Back repositories. Keep approved contracts, project specifications, and handoffs here. Root-level plans track cross-project work; `docs/contratos/` holds shared API and policy contracts; `docs/cambioGrupos/` contains phase history; and `docs/proyectos/<project>/` is the home for current project documentation. Use `.work/` only for temporary working material unless a project explicitly promotes an artifact into `docs/`.

## Build, Test, and Development Commands

There is no application manifest, build, or automated test suite in this repository. For documentation-only changes, run:

- `git diff --check` — catch whitespace errors.
- `git status --short` — confirm only intended files changed.
- `rg --files -g '*.md'` — locate Markdown documents and check referenced paths manually.

For implementation work, run the relevant Front/Back checks in those repositories and record the exact commands and outcomes in the project handoff here.

## Documentation Style

SIPLE Web uses PrimeNG for interactive controls and confirmation dialogs. Keep the user's draft when a confirmation is dismissed and give the cancellation action initial focus for destructive decisions. Use the same components in new features and in existing screens touched by the change.

Reuse the same component with the same appearance everywhere it is used. Define its visual styles in the component or the shared design system. Screens may control layout and available space only. Never duplicate a component, override its internal styles from a parent, or introduce screen-specific visual variants. When changing a shared component, check all its usages and preserve all information and actions.

Write concise Markdown with descriptive headings, short paragraphs, and lists for procedures or decisions. Keep filenames lowercase and hyphen-separated (for example, `edicion-espacio-spec-tecnico.md`). Use relative links within this repository and code formatting for API fields, environment variables, database objects, and commands. Preserve the distinction between approved requirements, proposals, observed evidence, and pending decisions; include dates when recording test results.

## Testing and Review

There are no repository-local tests. Verify changed links and terminology, compare the diff against the relevant contract, and ensure status/handoff documents agree. Do not report a manual or Front/Back test as passed unless it was actually run; record environment-dependent tests as pending with a clear next step.

## Commits and Pull Requests

Recent history uses the `docs:` prefix, such as `docs: documentar reenvio de horarios Oracle`. Follow that pattern with a brief Spanish summary. A pull request should state its purpose, list affected documents and decisions, link related contracts, and include validation evidence. Screenshots are unnecessary for text-only changes; include them only when a rendered visual is material.

## Security and Configuration

Never commit credentials, tokens, private connection details, or unnecessary real student/user data. Sanitize operational examples and test identifiers before adding them to durable documentation.
