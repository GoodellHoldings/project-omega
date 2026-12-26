# Project Omega component manager

OMG-UTL-001 · 0.1.0-alpha.1 · Prototype · Licensing under review

Gregory Goodell (@eurowabbit) defined the workflow and attribution requirements. OpenAI ChatGPT assisted with implementation.

## First use

Start with a clean main branch after Step 15. Extract the tools folder into the root of the GoodellHoldings/project-omega clone. Review Manage.ps1. Open PowerShell in the repository root. Run the following command.

```powershell
.\tools\component-manager\Manage.ps1
```

If local policy prevents running the script, use an approved environment. No elevated privileges, network access or Git command line are needed. Keep one manager open at a time. Pause concurrent edits and wait for sync to finish before making changes.

1. Choose I once. The manager expects the original Step 15 component tables. It stops if those tables have been customized.
2. Review the records, paths and suggested commit. Enter cancels. Type APPLY to write. Initialization updates eight paths, including the manager's own comment header.
3. Choose 9. Expect two components. Choose 0 to exit. Review the nine changed paths in GitHub Desktop, including this guide. Commit and push separately.
4. To check later, run `.\tools\component-manager\Manage.ps1 -Validate` from the root.

## Routine use

| Option | Effect |
|---|---|
| 1 | Allocate the next ID in a category. Create a comment-only YAML, Python, JavaScript or PowerShell starter and a documentation page. New entries start at Concept. |
| 2 | Edit a name and component dependencies. Enter keeps dependencies, none clears them. |
| 3 | Add a credit to the source header, component page and central contributor registry. Use a preferred name or Anonymous. |
| 4–6 | Record a version, development status or license label. Review actual license terms separately. |
| 7 | Retire a component while preserving its files and identifier. Active dependents block retirement. |
| 8–9 | List components or check registered paths, identifiers, dependency cycles and generated records. |
| R | Reverse the latest completed write if all affected files still match. A second R reverses that undo. |
| 0 | Exit. |

## Maintenance

[Registry](../../docs/components/README.md) · [JSON](../../docs/components/registry.json) · [Credits](../../CONTRIBUTORS.md)

The JSON file holds current records. Use the menu for changes. Preserve the omega comment markers and edit narrative outside generated sections. Original Step 15 credits remain as historical records. Handwritten summaries, dashboard indexes, older version references and licensing documents need separate editorial review. A license label alone does not update a license file.

Each write appends a dated changelog entry. Validation checks registered components only. It does not run components, evaluate licenses or verify Home Assistant behavior. Coordinate allocations across branches and clones before merging. Check out the current main branch before assigning new IDs.

Local undo snapshots in .git/omega-history contain full before and after file contents. They remain local to this clone, take disk space and are not encrypted. Do not put private deployment data in managed files. R restores file contents and may leave empty folders. If interrupted mid-write, review the pending JSON snapshot and GitHub Desktop changes before continuing. Automatic rollback covers ordinary write errors, not power loss.

Tested with PowerShell 7.4 on Linux in a disposable repository. Designed for Windows PowerShell 5.1, which still needs a Windows test.
