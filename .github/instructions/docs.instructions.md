---
description: READMEs, their generated tables and other Markdown files
applyTo: "**/*.md,.terraform-docs.yml"
---

# Documentation

- Short sentences, and only what the code and workflows really do: check it there before writing it.
- The root README describes the whole: directories, resources, secrets, workflows. Each directory's README says what it depends on, how to set it up and its own pitfalls. Something is explained in one place, and linked from the others.
- A new or changed directory, resource, secret, workflow or workspace name updates them in the same pull request.
- Never edit between `<!-- BEGIN_TF_DOCS -->` and `<!-- END_TF_DOCS -->`: the pre-commit hook rewrites it. To change a description, change it in the `.tf` file, then run `terraform-docs --config=.terraform-docs.yml <directory>`.
- No real e-mail address, IP address or Azure identifier in an example.
- In a Mermaid diagram, put every label in double quotes, otherwise `{`, `(` or `[` breaks it, and look at it on GitHub before merging.
