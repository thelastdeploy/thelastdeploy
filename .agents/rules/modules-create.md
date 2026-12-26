# The Last Deploy — Module Authoring Specification

> **v2 Note:** Curriculum in TLD v2 is stored in PostgreSQL and authored via the web **Curriculum Builder** or `tld pull <module-id>` / `tld publish <dir>` using JSON metadata (`module.json`, `lab.json`). The principles below still apply, while the exact v2 JSON schema is defined by `agent/internal/builder/types.go` and `web/backend/app/schemas/`.

**Version:** 1.1
**Purpose:** Authoritative guidelines for creating, modifying, and reviewing learning modules in The Last Deploy.

---

## 1. Purpose and Philosophy

The Last Deploy (TLD) is a hands-on DevOps and Platform Engineering learning platform.

Its modules are designed to teach practical technical skills through structured learning material and real-world laboratory exercises.

The objective is not to create documentation collections or command-reference tutorials. The objective is to help learners develop the ability to operate, configure, troubleshoot, and understand real systems.

Every module must follow these principles:

1. **Practical first:** Prioritize hands-on learning over theoretical explanations.
2. **Technically accurate:** Commands, configurations, outputs, and procedures must be correct.
3. **Progressive learning:** Introduce concepts in a logical order, building on previously taught knowledge.
4. **Real-world relevance:** Prefer realistic engineering scenarios over artificial exercises.
5. **Independent verification:** Every lab must have a reliable way to verify its expected outcome.
6. **Reproducibility:** Labs must work in the intended learner environment and be safely repeatable.
7. **No artificial content inflation:** Never create unnecessary sections or labs merely to increase module size.

## 2. Module Directory Structure

Every module follows this directory structure:

```text
module-name/
├── sections/
│   ├── 01-section-name/
│   │   ├── content.md
│   │   ├── section.yaml
│   │   └── labs/
│   │       └── lab-name/
│   │           ├── lab.yaml
│   │           ├── validator.sh
│   │           └── cleanup.sh
│   └── 02-another-section/
│       ├── content.md
│       └── section.yaml
└── module.yaml
```

### Required files

**Module level**

- `module.yaml`: Module metadata and configuration.

**Section level**

- `section.yaml`: Section metadata.
- `content.md`: Educational content.

**Lab level**

- `lab.yaml`: Lab metadata, instructions, and configuration.
- `validator.sh`: Lab completion verification.
- `cleanup.sh`: Environment cleanup.

All three lab files are mandatory, including for labs that appear simple.

Follow the existing repository conventions for optional files and additional directories.

### Directory naming

- Use lowercase kebab-case.
- Prefix section directories with sequential numbering.
- Use descriptive names that communicate the subject.
- Lab directory names should describe the task or outcome.
- Use the established `dkr-` prefix for Docker lab identifiers.
- Do not use arbitrary names, generic numbering, or ambiguous abbreviations.

Examples:

```text
01-container-fundamentals/
02-container-lifecycle/
03-container-networking/

dkr-create-custom-bridge/
dkr-recover-failed-container/
dkr-configure-persistent-storage/
```

## 3. Curriculum and Module Design

Before creating a module, inspect the existing curriculum.

The agent must:

1. Identify existing modules in the same technology track.
2. Understand their learning objectives and scope.
3. Identify overlapping topics.
4. Determine what knowledge is genuinely missing.
5. Define the new module's boundaries.
6. Identify prerequisites and appropriate difficulty.
7. Design the section structure before generating content.

### Module scope

A module should represent a meaningful technical subject.

Avoid creating modules that merely rename an existing topic or divide a subject into unnecessarily small fragments.

However, large technical domains must be divided into dedicated modules when their subtopics have enough depth to justify independent learning.

For example, Docker Compose is not limited to writing a basic Compose file. Its ecosystem includes:

- Compose specifications.
- Multiple Compose files and overrides.
- Profiles and environment interpolation.
- Networking.
- Storage.
- Dependencies and health checks.
- Development workflows.
- Production deployment.

These subjects can justify separate modules when their learning objectives are sufficiently distinct.

### Module independence

Every module must have a clearly defined scope.

Avoid teaching the same material repeatedly across multiple modules.

Some overlap is acceptable when a concept needs to be introduced briefly as prerequisite knowledge. However, detailed instruction should belong to the module responsible for that subject.

### Prerequisites

Modules should have appropriate prerequisites.

Do not assume learners have completed every module in a track.

A module should either:

- Build on clearly established prerequisite knowledge.
- Briefly introduce the required background.
- Explicitly identify the relevant prerequisite modules.

Follow the actual module metadata schema for representing prerequisites.

## 4. Section Design

Sections divide a module into meaningful learning stages.

A section should represent a coherent topic, not simply a fixed quantity of content.

### Variable section counts

There is no fixed number of sections per module.

A module may contain 3, 5, 6, 8, or any other appropriate number of sections.

The number must be determined by the subject's actual learning requirements.

Never force every module to have an identical section count.

### Section progression

Sections should generally progress from:

1. Conceptual understanding.
2. Configuration and implementation.
3. Practical operations.
4. Advanced usage.
5. Troubleshooting and realistic scenarios.

This is a general progression, not a mandatory template.

Some modules may need a completely different structure.

### Section completeness

Each section should:

- Have a clearly defined learning objective.
- Introduce the knowledge needed for its labs.
- Connect logically with surrounding sections.
- Avoid unnecessary repetition.
- Contain sufficient practical explanation.

A section without labs is acceptable when it provides necessary conceptual or preparatory knowledge.

Do not add labs merely to ensure every section contains one.

## 5. Educational Content — content.md

The `content.md` file is the primary teaching material.

It must teach the learner, not simply list commands or summarize documentation.

### Writing standards

- Use clear, technically accurate language.
- Explain concepts before introducing complex commands.
- Assume the learner may be unfamiliar with the topic.
- Introduce terminology before relying on it.
- Explain why a particular operation is needed.
- Include practical examples.
- Explain important command options and configuration fields.
- Show expected outputs where useful.
- Highlight common mistakes and their consequences.
- Explain relevant security and operational considerations.

Adapt the structure to the actual subject.

Not every section needs all these headings.

### Technical examples

All examples must be technically valid.

For command examples:

- Use correct syntax.
- Explain important flags.
- Identify prerequisites.
- Avoid unexplained placeholders.
- Distinguish commands that run on the host from those executed inside containers.
- Explain relevant expected behavior.

Never invent command output and present it as verified real-world output.

If an output is illustrative, make that clear.

### Teaching before testing

Labs must not depend on concepts that have never been introduced.

Before creating a lab, verify that the relevant knowledge is covered in the section or an explicitly identified prerequisite.

Do not use labs as a substitute for missing educational content.

### Mandatory Lab Tasks block

**Whenever a section contains one or more labs, its `content.md` MUST end with a `## Lab Tasks` section.**

This is mandatory. Do not omit it, even if the lab instructions already exist in the corresponding `lab.yaml` files.

The `## Lab Tasks` block must:

1. Include every lab belonging to that section.
2. Use each lab's actual identifier in its task heading.
3. Provide clear, actionable instructions for completing the lab.
4. Include the lab-start command using the correct lab identifier.
5. Explain the required work and expected outcome.
6. Include the validation command, normally `tld check`.
7. Keep instructions consistent with the corresponding `lab.yaml`, validator, and cleanup scripts.

Use this general format:

```markdown
## Lab Tasks

### Task 1: Descriptive Task Name (`lab-identifier`)

1. Start the lab:

   ```bash
   tld start lab-identifier
   ```

2. Perform the required configuration or operation.
3. Complete the remaining task requirements.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Another Descriptive Task (`another-lab-identifier`)

1. Start the lab:

   ```bash
   tld start another-lab-identifier
   ```

2. Perform the required operations.
3. Validate your solution:

   ```bash
   tld check
   ```
```

This is a structural example, not a fixed task template. Adapt the instructions to the actual lab.

**Important rules:**

- Do not include labs from other sections.
- Do not omit any lab in the current section.
- Do not invent lab identifiers or instructions.
- Do not simply copy vague descriptions from `lab.yaml`; provide actionable task steps.
- Do not disclose the complete solution when the lab is intended to test independent problem-solving.
- If a lab requires creating files, directories, configurations, or resources, explicitly describe the required paths and expected contents where appropriate.
- If a lab has multiple meaningful tasks, explain them clearly rather than compressing everything into one vague instruction.
- Keep the `## Lab Tasks` block at the very end of `content.md`, after all educational explanations and examples.

**If a section has no labs, do not add an empty `## Lab Tasks` heading.**

Before completing a section, explicitly compare its `labs/` directory against the `## Lab Tasks` block in `content.md` to ensure every lab is represented.

## 6. Lab Design

Labs are the core of The Last Deploy.

They should give learners practical experience with real tools, configurations, systems, and operational problems.

### Lab objectives

Every lab must have a specific, verifiable objective.

Good examples:

- Configure a custom Docker bridge network.
- Recover a container that fails during startup.
- Persist database data using a named volume.
- Build a multi-stage container image.
- Diagnose an application that cannot communicate with another service.

Avoid vague tasks such as:

- Learn Docker networking.
- Understand volumes.
- Explore containers.
- Practice commands.

### Variable lab counts

There is no fixed number of labs per section or module.

Some sections may have one or two labs. Others may have five, six, or more.

The number depends on:

- Topic complexity.
- Number of distinct skills.
- Practical scenarios available.
- Appropriate difficulty progression.
- Whether separate tasks provide genuinely different learning value.

Do not create filler labs.

Do not artificially distribute labs evenly across sections.

A section with more technical depth may naturally contain more labs than another section.

### Lab variety

Use different types of exercises throughout a module:

- Configuration tasks.
- Implementation tasks.
- Inspection and analysis.
- Troubleshooting.
- Failure recovery.
- Optimization.
- Security hardening.
- Real-world operational scenarios.

Not every module needs every type.

Prefer meaningful variety over repeatedly asking learners to perform slightly different versions of the same command.

### Lab difficulty

Difficulty must reflect the actual problem-solving requirements.

Consider:

- Number of steps.
- Required prior knowledge.
- Complexity of the environment.
- Amount of independent investigation.
- Number of interacting components.
- Consequences of incorrect configuration.

Do not make a lab difficult merely by hiding information or using obscure command syntax.

### Lab independence

Labs should be independently solvable unless a deliberate dependency is part of the learning design.

Do not assume that a learner has completed an earlier lab or that resources created in another lab still exist.

Each lab must establish or document its own starting conditions.

## 7. Lab Instructions — lab.yaml

The lab instructions must clearly communicate the task.

They should describe:

- The scenario or problem.
- The initial situation.
- What the learner needs to accomplish.
- Relevant constraints.
- Expected final state.
- Any important environmental details.

Do not disclose the exact solution in the task description.

Hints should guide learners toward the solution without simply giving away every command.

### Consistency with content.md

The task instructions in `lab.yaml` and the corresponding entry in the section's `content.md` must describe the same lab objective.

The `content.md` entry provides the learner with the section-level task workflow, while `lab.yaml` provides the lab's own instructions and metadata.

When either is modified, review the other to prevent inconsistencies.

### Lab realism

Prefer realistic scenarios.

For example, instead of asking:

"Create a Docker volume."

Use a scenario where an application needs persistent storage and the learner must configure the appropriate volume.

The task should still have a clearly verifiable outcome.

### Metadata

Follow the existing TLD `lab.yaml` schema exactly.

Do not invent, rename, or remove fields.

Use appropriate:

- Titles and descriptions.
- Difficulty values.
- XP values.
- Tags.
- Instructions.
- Hints.
- Environment configuration.
- Other supported metadata.

Inspect existing modules to determine the correct structure and accepted values.

## 8. Lab Validation — validator.sh

The validator is responsible for determining whether the learner has successfully completed the lab.

### Validation principles

1. Verify the expected final state.
2. Do not rely solely on command history.
3. Verify actual system configuration and behavior.
4. Handle missing resources gracefully.
5. Produce meaningful failure messages.
6. Exit with the appropriate success or failure status.
7. Avoid modifying the learner's environment during validation.

### Validate outcomes, not commands

For example, if a learner must create a persistent Docker volume, validate:

- Whether the volume exists.
- Whether it has the expected configuration.
- Whether the relevant container uses it.
- Whether the expected persistence behavior is achieved, where applicable.

Do not merely check whether the learner executed `docker volume create`.

### Robustness

Validators must account for:

- Unexpected but valid resource names when the task permits them.
- Different command output formatting.
- Missing Docker resources.
- Temporary service startup delays.
- Environmental variations.
- Repeated validation attempts.

Do not use brittle checks based on exact human-readable command output when a structured inspection is available.

### Safety

Validators must never perform destructive operations against unrelated learner resources.

They should be read-only wherever possible.

## 9. Lab Cleanup — cleanup.sh

Every lab must include a cleanup script.

Cleanup is responsible for restoring the environment to an appropriate initial state.

### Cleanup principles

- Remove resources created by the lab.
- Avoid touching unrelated resources.
- Handle resources that no longer exist.
- Be safe to execute repeatedly.
- Avoid deleting persistent user data that the lab did not create.
- Handle partial lab completion.
- Return an appropriate exit status.

### Resource ownership

Use identifiable resource names and labels where appropriate.

Cleanup should target only resources that belong to the current lab.

Avoid broad destructive commands such as indiscriminate container, image, volume, or network pruning.

Never assume that every resource matching a generic prefix belongs to the lab.

### Idempotency

Running cleanup multiple times should not cause additional damage or unexpected failures.

## 10. Technical Accuracy and Environment Compatibility

All modules must target the environment supported by TLD.

Before authoring a module:

1. Inspect the supported learner environment.
2. Verify available tools and versions.
3. Identify required permissions.
4. Check whether commands require elevated privileges.
5. Verify networking and service dependencies.
6. Test important procedures wherever possible.

Do not assume that a command works identically across all Linux distributions.

Document distribution-specific behavior where relevant.

Do not introduce dependencies that are unavailable in the standard lab environment without explicitly accounting for their installation and availability.

Avoid requiring paid services or external accounts unless the learning objective genuinely requires them and the dependency is documented.

## 11. Security and Safety

Labs must be safe to execute in the intended learning environment.

Special care is required for:

- Privileged containers.
- Host filesystem mounts.
- Docker socket access.
- Firewall modifications.
- Network configuration.
- Kernel parameters.
- Resource exhaustion.
- Destructive storage operations.
- Secrets and credentials.
- Remote Docker daemon access.

Explain risks where relevant.

Never expose real credentials, API keys, tokens, or private information in examples.

Use disposable environments for intentionally destructive exercises.

Avoid introducing unsafe configurations as recommended production practices.

## 12. Difficulty and Learning Progression

Modules belong to the established TLD learning levels:

- Foundational
- Beginner
- Intermediate
- Advanced
- Expert

The assigned level should reflect the knowledge and practical skills required to complete the module.

Sections and labs should generally progress in difficulty.

However, do not force every module into an identical difficulty curve.

An advanced troubleshooting module may begin with a short diagnostic exercise before moving into complex incidents.

An expert module may require substantial independent investigation from its first lab.

Follow the repository's actual metadata conventions for difficulty representation.

## 13. Quality Assurance

Before marking a module complete, verify its structure and implementation.

### Structural validation

- Module directory follows naming conventions.
- Module contains `module.yaml`.
- Every section contains `section.yaml`.
- Every section contains `content.md`.
- Every lab contains `lab.yaml`.
- Every lab contains `validator.sh`.
- Every lab contains `cleanup.sh`.
- No accidental duplicate directory names or identifiers exist.

### Content validation

- Module scope is clear.
- Sections follow a logical progression.
- Content teaches the concepts required by its labs.
- Technical examples are accurate.
- No unnecessary duplication exists.
- Labs have meaningful learning objectives.
- Difficulty is appropriate.
- No filler content has been introduced.

### Lab Tasks validation

For every section:

- [ ] Inspect whether the section contains labs.
- [ ] If labs exist, confirm `content.md` ends with `## Lab Tasks`.
- [ ] Confirm every lab in the section is represented.
- [ ] Confirm every task uses the correct lab identifier.
- [ ] Confirm every task includes the correct `tld start` command.
- [ ] Confirm the task instructions accurately describe the expected work.
- [ ] Confirm validation instructions include `tld check`.
- [ ] Confirm no empty `## Lab Tasks` heading exists in sections without labs.
- [ ] Confirm the block is the final content in `content.md`.

**Do not consider a section complete until this check has passed.**

### Script validation

- Shell scripts use appropriate error handling.
- Scripts have valid syntax.
- Validators check actual outcomes.
- Cleanup scripts are safe and idempotent.
- Scripts do not depend on accidental host state.
- Resource names and paths are handled safely.

### YAML validation

- YAML is syntactically valid.
- Required fields are present.
- Field names match the existing schema.
- Values use accepted formats.
- No unsupported metadata fields are introduced.

### Functional validation

Where possible:

- Run the lab from its initial state.
- Complete the lab using the provided instructions.
- Execute its validator.
- Confirm successful validation.
- Execute cleanup.
- Confirm the environment has been restored.
- Repeat validation and cleanup where applicable.

Do not claim a lab has been tested if it has only been reviewed statically.

## 14. Existing Repository Conventions Take Precedence

This specification defines authoring principles and requirements.

The actual repository implementation defines the accepted schemas and technical conventions.

Before creating files, inspect existing modules and their corresponding files.

Use existing working examples to establish:

- `module.yaml` structure.
- `section.yaml` structure.
- `lab.yaml` structure.
- XP and difficulty conventions.
- Supported metadata.
- Validator conventions.
- Cleanup conventions.
- Shell scripting standards.

Do not guess schema fields or introduce incompatible formats.

If the specification conflicts with an established, working repository convention, investigate the conflict rather than silently introducing a new format.

## 15. Final Authoring Checklist

Before considering a module complete, verify the following.

### Curriculum

- [ ] Module has a distinct and meaningful scope.
- [ ] Existing curriculum has been inspected.
- [ ] Overlapping content has been avoided.
- [ ] Learning objectives are clearly defined.
- [ ] Prerequisites are appropriate.
- [ ] Section count reflects actual subject depth.

### Educational content

- [ ] Every section has meaningful content.
- [ ] Concepts are explained before being tested.
- [ ] Examples are technically accurate.
- [ ] Commands and configurations are explained.
- [ ] Common mistakes are addressed where relevant.

### Labs

- [ ] Every lab has a clear objective.
- [ ] Lab count is determined by educational value.
- [ ] Lab instructions are actionable.
- [ ] Difficulty is appropriate.
- [ ] Labs are independently solvable where intended.
- [ ] Lab scenarios provide practical value.

### Section Lab Tasks

- [ ] Every section containing labs ends its `content.md` with `## Lab Tasks`.
- [ ] Every lab in that section is included in the block.
- [ ] Lab identifiers and start commands are correct.
- [ ] Instructions accurately reflect each lab's requirements.
- [ ] Every task includes validation instructions using `tld check`.
- [ ] Sections without labs do not contain an empty Lab Tasks block.

### Implementation

- [ ] Every lab has `lab.yaml`.
- [ ] Every lab has `validator.sh`.
- [ ] Every lab has `cleanup.sh`.
- [ ] Validators verify actual outcomes.
- [ ] Cleanup scripts are safe and idempotent.
- [ ] Scripts follow repository conventions.

### Quality

- [ ] YAML syntax is valid.
- [ ] Shell syntax is valid.
- [ ] No duplicate identifiers exist.
- [ ] Environment compatibility has been considered.
- [ ] Security implications have been addressed.
- [ ] Functional testing status is accurately reported.

---

## Final Principle

The Last Deploy is a hands-on engineering learning platform.

A successful module is not one that contains the most sections, the most labs, or the largest amount of documentation.

A successful module is one that teaches a meaningful technical subject, gives learners sufficient practical experience, and prepares them to solve problems they may encounter in real engineering environments.

**Optimize for learning value, technical depth, and practical experience — never for artificial content volume.**