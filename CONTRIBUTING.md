# Contributing to Bugema Linux

Thank you for your interest in contributing to **Bugema Linux**, an open-source project of the **Bugema Open Source Community (BOSC)** at Bugema University, Uganda.

Bugema Linux is developed as both an institutional open-source technology project and a practical learning and research platform. Contributions from students, staff, researchers, developers, alumni, and the wider open-source community are welcome.

## 1. Before You Contribute

Before starting work, please:

1. Read this document.
2. Check the existing GitHub issues.
3. Avoid duplicating an existing issue or feature.
4. Create or identify an issue describing the work.
5. Discuss major architectural or security changes before implementation.
6. Follow the project's coding, documentation, testing, and security practices.

## 2. Contribution Areas

Contributors may participate in areas including:

* Linux system configuration
* Desktop customization
* Bugema branding
* Software packaging
* Development tools
* Educational applications
* Networking
* Cybersecurity
* Artificial intelligence
* Internet of Things
* System administration
* Installer development
* Testing and quality assurance
* Build automation
* DevOps and CI/CD
* Documentation
* User experience
* Research and experimentation

## 3. GitHub Workflow

Bugema Linux follows an issue-driven development workflow.

```text
Issue
  ↓
Assignment
  ↓
Feature Branch
  ↓
Development
  ↓
Testing
  ↓
Pull Request
  ↓
Review
  ↓
Approval
  ↓
Merge
```

Contributors should normally avoid committing directly to the `main` branch.

## 4. Issues

Before beginning significant work, create or identify a GitHub issue using the appropriate template in `.github/ISSUE_TEMPLATE/`:

* **Bug Report** (`bug_report.md`): Reproducible defects or unexpected behavior.
* **Feature Request** (`feature_request.md`): New features, tooling, or workflow/governance enhancements.
* **Student Contribution Proposal** (`student_contribution.md`): Course-linked student proposals for Open Source Systems.

A good issue should clearly explain:

* What needs to be done
* Why it is needed
* Expected outcome and acceptance criteria
* Relevant technical information and affected components
* Testing requirements
* Documentation requirements

For student assignments, the issue may be created by the course instructor, project team, or student using the Student Contribution or Feature Request template.

### Feature Request Triage and Approval

To prevent duplicate work and unreviewed scope changes, new feature requests follow a structured triage-to-approval flow before implementation begins:

1. **Submission (`triage`):** Contributor submits a Feature Request issue with problem statement, target beneficiaries, proposed approach, and acceptance criteria.
2. **Initial Triage:** A maintainer or relevant Technical Team Lead checks for duplicates, verifies alignment with `ROADMAP.md` and `GOVERNANCE.md`, and checks whether an Architecture Decision Record (ADR) is required.
3. **Discussion (`needs-discussion`):** Cross-team or architectural proposals are discussed openly in the issue comments (or an ADR draft) before coding starts.
4. **Approval (`approved`) and Assignment:** Once scope, security, and testing expectations are agreed upon, a maintainer or Technical Team Lead marks the issue `approved` and assigns an owner.
5. **Implementation:** Only after approval/assignment should the contributor create a feature branch and begin implementation.

## 5. Branches

Create a separate branch for your work.

Recommended naming conventions:

```text
feature/desktop-theme
feature/installer
feature/software-packages
feature/network-tools
feature/build-system

fix/boot-error
fix/package-conflict

docs/installation-guide
docs/user-guide

test/virtualbox-installation
test/hardware-compatibility
```

Keep branch names short and descriptive.

## 6. Commits

Use clear and meaningful commit messages.

Recommended prefixes include:

```text
feat:     new functionality
fix:      bug correction
docs:     documentation
test:     testing
build:    build system
ci:       continuous integration
security: security-related change
refactor: code restructuring
chore:    maintenance
```

Examples:

```text
feat: add Bugema desktop branding
fix: resolve network configuration issue
docs: add installation instructions
test: validate ISO in VirtualBox
build: configure ISO build environment
ci: add automated build workflow
security: update package verification process
```

Avoid vague messages such as:

```text
update
changes
my work
final
new stuff
```

## 7. Pull Requests

All significant changes should be submitted through a Pull Request using the repository template (`.github/PULL_REQUEST_TEMPLATE.md`).

A Pull Request should:

* Reference the relevant approved issue (for example, `Closes #25`).
* Clearly describe the changes and affected components.
* Explain how the changes were tested and include verification evidence.
* Include documentation updates where necessary.
* Identify known limitations.
* Remain scoped strictly to one issue (avoid bundling unrelated work).
* Exclude generated OS metadata artifacts (such as `:Zone.Identifier`, `.DS_Store`, or `Thumbs.db`), temporary files, secrets, or credentials.

Example:

```text
Closes #25
```

## 8. Code Review

Pull Requests may be reviewed by:

* Project maintainers
* Relevant technical team leads
* Assigned student reviewers
* Subject-matter experts

Reviewers may request:

* Code changes
* Additional tests
* Documentation
* Security improvements
* Architectural clarification

Contributors should respond constructively to review comments.

### Minimum Approval and Merge Criteria

Before a Pull Request is merged into `main`, it must satisfy all of the following gates:

1. **Linked Issue:** References an approved GitHub issue (`Closes #<number>` or `Refs #<number>`).
2. **PR Template Completed:** Summary, testing evidence, documentation status, and pre-review checklist are filled out.
3. **Peer Review:** At least one constructive peer review is completed for student and community contributions.
4. **Maintainer or Team Lead Approval:** At least one maintainer (or relevant Technical Team Lead for routine area changes) approves the PR; contributors and maintainers must not merge their own significant changes unreviewed.
5. **Clean Branch Hygiene:** No unrelated files, unresolved merge conflicts, secrets, or OS metadata files are present.

## 9. Testing

Changes should be tested before submitting a Pull Request.

Depending on the contribution, testing may include:

* Virtual machine testing
* Hardware testing
* Installation testing
* Boot testing
* Network testing
* Application testing
* Security testing
* Regression testing
* Build testing

Testing results should be documented in the Pull Request.

## 10. Documentation

Technical changes should include appropriate documentation.

Examples include:

* Installation instructions
* Configuration instructions
* User guides
* Administration procedures
* Troubleshooting information
* Architecture documentation
* Development documentation

Documentation is considered part of the implementation rather than an optional addition.

## 11. Security

Security issues should not be publicly disclosed through ordinary GitHub issues when they could expose a vulnerability.

Security-related reports should follow the project's security reporting procedure.

Contributors should never intentionally introduce:

* Malware
* Backdoors
* Credential theft
* Unauthorized access mechanisms
* Destructive code
* Deliberately vulnerable configurations

## 12. Student Contributions

Students participating through the Open Source Systems course are encouraged to make genuine contributions to the Bugema Linux project.

Student work should:

* Be associated with a GitHub issue.
* Use a feature or task branch.
* Include appropriate commits.
* Be tested.
* Be submitted through a Pull Request.
* Receive peer review.
* Follow project standards.

Student contributions may become part of the main Bugema Linux project after technical review and approval.

Academic assessment and production acceptance are separate processes.

A contribution may receive academic credit while still requiring additional technical work before being merged into the production project.

## 13. Intellectual Property

Contributors are responsible for ensuring that the code, documentation, artwork, configurations, and other materials they submit can legally be contributed to the project.

Do not submit:

* Proprietary software
* Copyrighted materials without permission
* Confidential institutional information
* Personal information
* Credentials or secrets
* Unlicensed third-party assets

## 14. Third-Party Software

Bugema Linux may incorporate software from upstream open-source projects.

Contributors must respect the licenses and conditions applicable to third-party software.

Where appropriate, dependencies and licenses should be documented.

## 15. Communication

Technical discussions should preferably take place through the project's GitHub issues, discussions, and Pull Requests so that decisions remain accessible to future contributors.

Major architectural decisions should be documented rather than relying only on private conversations.

## 16. Quality Standards

Contributors should aim to produce work that is:

* Correct
* Secure
* Reproducible
* Maintainable
* Well documented
* Tested
* Understandable
* Compatible with the project architecture

## 17. Recognition

Meaningful contributions may be recognized through:

* GitHub contribution history
* Release notes
* Project documentation
* Contributor acknowledgements
* Student project records
* Research and publication opportunities where appropriate

## 18. Questions

If you are unsure about how to contribute, open a GitHub issue or discussion describing the problem and the proposed work.

---

**Bugema Linux**

**Bugema Open Source Community (BOSC)**
**Bugema University, Uganda**

> **Learn. Build. Share. Innovate.**
