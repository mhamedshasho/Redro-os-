# Contributing to Redro OS

Contributions from Linux users, developers, designers, testers, translators, and documentation writers are welcome.

## Before starting

- Read [AGENTS.md](AGENTS.md), [README.md](README.md), and [project status](docs/PROJECT_STATUS.md).
- Read the relevant architecture, product, build, and asset-policy documents.
- Search open issues and pull requests to avoid duplicated work.
- For substantial changes, open an issue first and agree on expected behavior.

## Useful contributions

- Test the Core live image in a virtual machine and submit reproducible findings.
- Improve Arabic documentation and onboarding.
- Review accessibility, keyboard navigation, contrast, and desktop usability.
- Audit package selection and explain proposed additions or removals.
- Improve build diagnostics without weakening validation.
- Review license and attribution records.
- Help plan Core Light without claiming it is implemented.

## Development principles

- Keep changes focused and explain the user problem they solve.
- Prefer upstream-supported packages and native desktop tools.
- Keep Fedora and Debian instructions separate.
- Avoid duplicate utilities and unnecessary dependencies.
- Do not add analytics, telemetry, cloud accounts, or network services without a clear requirement and privacy review.
- Preserve accessibility and localization.
- Never reduce security or disk safety to simplify a demo.

## Pull request checklist

- [ ] Problem and intended result are clear.
- [ ] Affected edition and components are identified.
- [ ] Package, repository, licensing, and security implications are documented.
- [ ] Relevant syntax checks and tests were run.
- [ ] Unrun tests are explicitly identified.
- [ ] Documentation and known limitations are updated.
- [ ] ISO changes include source commit, exact size, SHA-256, boot mode, and VM results where available.
- [ ] Installer/storage changes include disposable-VM test evidence.
- [ ] Logs and screenshots contain no secrets or personal data.

## Bug reports

Include edition, ISO/build identifier, host or VM configuration, firmware mode, exact steps, expected and actual results, and relevant logs. Remove usernames, tokens, private paths, and personal data before attaching logs.

## Licensing

Only contribute material you have the right to distribute. Preserve required license texts, copyright notices, and attribution. Do not submit third-party artwork or binaries with unclear redistribution terms.