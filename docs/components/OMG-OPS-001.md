# OMG-OPS-001 · Primary Operations Console

**OPSMAIN · 0.1.0-alpha.2 · Prototype · Goodell Integrated Systems**

[Dashboard source](../../dashboards/opsmain/opsmain.yaml) · [Entity checklist](../../dashboards/opsmain/entities.md)

OPSMAIN gives a desktop operator one place to check household status, inspect alerts and open controls. The ten views share navigation and button templates.

## Views

| View | Route |
|---|---|
| Command & Control | `/omega-ops/operations` |
| Environmental Systems | `/omega-ops/environment` |
| Security | `/omega-ops/security` |
| Household Systems | `/omega-ops/systems` |
| Media Systems | `/omega-ops/media` |
| Master Bedroom Roku | `/omega-ops/roku-master` |
| Living Room Roku | `/omega-ops/roku-living` |
| Garage Roku | `/omega-ops/roku-garage` |
| Engineering | `/omega-ops/engineering` |
| Audio Zones | `/omega-ops/audio` |

## Test installation

1. Use a separate Home Assistant test instance with simulated devices. Install button-card and layout-card including grid-layout. The dashboard also uses Home Assistant Assist, history and template rendering.
2. Create a separate dashboard with URL path `omega-ops`. Copy the full YAML into its raw configuration editor. Keep button_card_templates and views together.
3. Expect missing entities until mapped. Work from a private copy. Replace each complete placeholder throughout the file, including JavaScript, template expressions and service targets. Start with one simulated temperature sensor.
4. Open Operations, visit all ten views and check the return links. Compare the temperature with the simulated state, then make it unavailable and check the display.
5. Check new alerts, low battery, long labels, keyboard navigation, zoom and contrast. Verify controls with simulated targets only. Remove the test dashboard to roll back.

## Privacy and limitations

This is interactive. Assist can use the configured voice pipeline. Music requests can create a task or persistent notification. Diagnostics can display real instance data. Access controls, alarm, TV and switch actions require isolated testing. Hidden navigation is not access control. Do not publish screenshots of live diagnostics or commit a private entity map.

The COMPUTER control depends on frontend behavior. Music requests do not establish playback. Missing integrations may produce errors. Rendering, accessibility and device behavior remain unverified.

## Contributors

| Contributor | Work |
|---|---|
| [Gregory Goodell](https://github.com/eurowabbit) | Original console design and development |

Record future contributions here, in the YAML header and in [CONTRIBUTORS.md](../../CONTRIBUTORS.md) using each person's preferred credit.

## Development history

| Version | Change |
|---|---|
| 0.1.0-alpha.1 | Adapted the LCARS Titan 4.7 console for a standalone prototype with example entities and portable navigation. |

## Licensing

Under review. Terms for future versions may change without notice. See [LICENSING.md](../../LICENSING.md). Third-party components retain their own terms.

## Titan 5.0.6 preview

OPSMAIN retains ten views. The fixed dock includes seven sections and Assist. The lower-right corner leaves 46 extra CSS pixels for WallPanel settings. Audio is section 06 and Engineering is 07. Guest Bedroom labels are consistent.

Install button-card and layout-card. Card-mod styles the diagnostics table. Kiosk Mode and WallPanel are optional for dedicated displays. Use /omega-ops/operations on an isolated test instance. Map the 59 example entities using the existing checklist. Diagnostics can show live data. A LOCKED label does not enforce authorization.

Private baseline testing covered desktop navigation, typed Assist and the Fire HD 8 kiosk layout across the 5.0.x series. The sample configuration, voice, individual device commands and 10-inch layout still need verification.

<!-- omega-metadata -->
## Registry details

0.1.0-alpha.2 / Prototype / Under review

Component dependencies - None registered

[Source](../../dashboards/opsmain/opsmain.yaml) / [Licensing](../../LICENSING.md)

### Contributor record

- Gregory Goodell (@eurowabbit) - original design and development
<!-- /omega-metadata -->
