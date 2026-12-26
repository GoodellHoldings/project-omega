# Components

**Project Omega | Goodell Integrated Systems**

## Purpose

Individual component documentation and contributor recognition.

## Development status

This directory is part of the Project Omega development framework.
Individual components may be at different stages of development.

## Documentation

Each component should include its purpose, requirements,
configuration instructions, development history and known limitations.

## Contributor recognition

Contributors are credited in the relevant source files,
individual component documentation and project contributor registry,
subject to their attribution preferences.

## Licensing

Licensing is evaluated individually for each component.
Refer to the applicable license and project licensing policy.

Licensing terms for future releases may change without notice.

---

[Project Home](../../README.md) |
[Contributors](../../CONTRIBUTORS.md) |
[Licensing](../../LICENSING.md)

Goodell Holdings LLC | Chico, California

<!-- OMEGA-REGISTRATION-OPS-001 -->
---

## Master component registry

The Project Omega component registry provides a permanent
record of individually maintained software, hardware,
interfaces and supporting resources.

<!-- omega-registry -->
### Registered components

| ID | Component | Version | Status | License | Resources |
|---|---|---|---|---|---|
| [OMG-OPS-001](OMG-OPS-001.md) | Primary Operations Console | 0.1.0-alpha.1 | Prototype | Under review | [Source](../../dashboards/opsmain/opsmain.yaml) / [Credits](../../CONTRIBUTORS.md) |
| [OMG-UTL-001](OMG-UTL-001.md) | Component Registration Utility | 0.1.0-alpha.1 | Prototype | Under review | [Source](../../tools/component-manager/Manage.ps1) / [Credits](../../CONTRIBUTORS.md) |
<!-- /omega-registry -->

### Component classification

| Prefix | Classification |
|---|---|
| OMG-OPS | Operations consoles and interfaces |
| OMG-ENV | Environmental systems |
| OMG-SEC | Security and access control |
| OMG-SYS | Household and building systems |
| OMG-MED | Media and entertainment |
| OMG-AUD | Audio distribution |
| OMG-ENG | Engineering and diagnostics |
| OMG-AI | Artificial intelligence |
| OMG-VCE | Voice interaction |
| OMG-ACC | Accessibility and assistive technology |
| OMG-HW | Hardware |
| OMG-NET | Networking and communications |
| OMG-AUT | Automations |
| OMG-UTL | Utilities and development tools |
| OMG-SUP | Customer support and diagnostics |
| OMG-DOC | Documentation resources |

### Development status definitions

| Status | Definition |
|---|---|
| Concept | Proposed for future development |
| Experimental | Initial development and evaluation |
| Prototype | Available for controlled testing |
| Stable | Validated for supported use |
| Retired | Removed from active development and historically preserved |

### Component identification standard

Component identifiers follow the format:

`OMG-CATEGORY-NUMBER`

Example:

`OMG-OPS-001`

Identifiers are assigned sequentially within each category.

### Permanent identification policy

- Each registered component receives a unique identifier.
- Identifiers are never recycled.
- Retired components retain their original identifiers.
- Component names may change without changing their identifier.
- Version changes do not require new identifiers.
- Replacement components receive their own identifiers.
- Relationships between superseded and replacement components
  should be documented.

### Registration requirements

Each registered component should include:

- Permanent component identifier
- Component name
- Current version
- Development status
- Original developer
- Contributor recognition
- Source location
- Technical documentation
- Dependencies
- Known limitations
- Applicable licensing information
- Development history

### Contributor recognition

Contributors must be recognized in the applicable source
file, individual component documentation and central
contributor registry according to their attribution preferences.

### Licensing

Components are evaluated individually for licensing.

A component's registration does not establish permission
to redistribute, commercialize or rebrand it.

Refer to the applicable component license and repository
licensing documentation.

Licensing terms for future versions may change without notice.

---

[Project Home](../../README.md) |
[Contributors](../../CONTRIBUTORS.md) |
[Licensing](../../LICENSING.md) |
[Changelog](../../CHANGELOG.md)
