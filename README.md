# OpenProject dashboards for Grafana

Five linked Grafana dashboards for [OpenProject](https://www.openproject.org/) work packages, published by **ITOM Group**.
They read live from the OpenProject API v3 through the [Infinity datasource](https://grafana.com/grafana/plugins/yesoreyeram-infinity-datasource/).
Nothing is copied or stored, and nothing is written to OpenProject.

| Dashboard | What it shows |
|---|---|
| **OpenProject – Work packages** | Open, in progress, overdue, unassigned, new (30 days) and closed work packages; breakdown by project, assignee, status, type and priority; lists of overdue, high-priority and all open work packages |
| **OpenProject – Data quality & housekeeping** | Open work packages without a due date or assignee, “New” for more than 30 days, unchanged for more than 30 days, overdue; a matrix per project and per assignee; clean-up lists |
| **OpenProject – My tasks** | For a selected person: assigned, in progress, overdue, due in 14 days, high priority, accountable |
| **OpenProject – Dates & deadlines** | Overdue (total, > 7 days, > 30 days), due in 7 and 30 days, start passed but still “New”, due date without start date and vice versa, duration over 90 days, active in the time range; matrix per project and per assignee; work packages active in the selected time range |
| **OpenProject – Details** | Target of every click: the work packages behind a key figure, bar, pie slice or matrix cell, with breakdowns by project, assignee and status |

![Work packages](screenshots/work-packages.png)

More screenshots: [data quality](screenshots/data-quality-full.png), [my tasks](screenshots/my-tasks-full.png), [dates & deadlines](screenshots/dates-full.png), [details after a click](screenshots/details.png), [work packages, full page](screenshots/work-packages-full.png). All screenshots show fictional demo data.

Counts and breakdowns are computed by OpenProject (`total`, `groupBy`), and lists request only the fields they show, so responses stay small even with many work packages. IDs and subjects in tables link to the work package in OpenProject.

## Requirements

- Grafana 12 or later (tested with 13.2.4)
- Infinity datasource 4.0 or later (tested with 4.1.3 and 4.1.8)
- OpenProject with API v3 (tested with 17.9) and an API token

## Setup

1. **Create an API token in OpenProject.** We recommend a dedicated user with read-only permissions on the projects you want to report on: every Grafana user who can use the datasource sees what this user sees. Create the token under *My account → Access tokens → API*.
2. **Add an Infinity datasource in Grafana** (*Connections → Data sources → Add → Infinity*):
   - *Authentication*: **Basic Authentication**, user name `apikey`, password = the API token
   - *Allowed hosts*: your OpenProject URL, e.g. `https://openproject.example.com`
3. **Import the dashboards** (*Dashboards → New → Import*), either by ID from grafana.com or by uploading the JSON files from [`dashboards/`](dashboards/). Choose the datasource from step 2 and enter your OpenProject URL **without a trailing slash**. Import all five so the links between them work: every click opens *OpenProject – Details*.

## Adapting to your OpenProject

Status and priority IDs differ between OpenProject instances. The dashboards therefore select them by **name** through three hidden variables (*Dashboard settings → Variables*):

| Variable | Default regex | Used for |
|---|---|---|
| `status_new` | `/^(?:New)$/` | “New” for more than 30 days |
| `status_in_progress` | `/^(?:In progress)$/` | “In progress” counts |
| `priority_high` | `/^(?:High\|Immediate)$/` | high-priority counts and lists |

If your statuses or priorities have other names, for example in a German installation, change the regex, e.g. `/^(?:In Bearbeitung)$/`, and save the dashboard. Keep the `(?:…)` form: a plain capturing group `(…)` would make Grafana send the name instead of the ID, and OpenProject would reject the query.

“Open” and “closed” use the status flags configured in OpenProject, so they need no adaptation.

## Click-through

Click a key figure, a bar, a pie slice or a cell of a matrix to open **OpenProject – Details** with exactly those work packages. Project, person, time range and *Time range applies to* are passed along. Its breakdowns are clickable again to narrow down further; the browser’s back button returns to where you came from. *Reset filters* in the dashboard header restores the default selection and time range.

“Duration > 90 days” is computed in Grafana; its click opens the matching table full screen instead.

## Time range

The time picker filters by the date chosen in the **Time range applies to** variable: *no filter* (default), *Due date*, *Start date*, *Active in range* (start–due overlaps the range), *Created* or *Updated*.
Panels that already filter by that date keep their own condition, e.g. “Overdue” ignores the time range when it applies to the due date.

## Known limits

- **Archived projects** are not offered in the project filter, because OpenProject rejects them in work package filters.
- Lists show up to 1,000 work packages (`maximumAPIV3PageSize` of OpenProject). Counts and breakdowns are not limited.
- The OpenProject API cannot group by date and does not return a closing date. Trends over time would need a separate collector and are not included.
- A table with no matching work packages shows “No data”. That is not an error.
- Milestones have a single date in OpenProject (`date`), so their Start and Due cells stay empty in the lists.
- “Duration over 90 days” is computed in Grafana from the list of open work packages with both dates, so it shares the 1,000 row limit.

## Checks

`tests/test_dashboards.py` checks that the dashboards stay importable and generic: datasource and URL only through import inputs, no hard-coded status or priority IDs, English texts only. It runs on every push and pull request.

```bash
pip install pytest
pytest
```

## Contributing

Issues and pull requests are welcome. The JSON files are generated by ITOM Group from an internal source, so a pull request is taken over there and the files are regenerated. Please describe the change and, if possible, attach the dashboard JSON exported with *Export → Export as JSON → Export for sharing externally*.

The screenshots come from a throwaway OpenProject container filled with [`demo/seed_demo_data.rb`](demo/seed_demo_data.rb).

## Support and custom dashboards

ITOM Group offers setup, adaptation to your OpenProject configuration and further reporting, e.g. combining OpenProject with time tracking.

## Keywords

OpenProject Grafana integration, OpenProject dashboard, OpenProject reporting, OpenProject metrics, OpenProject KPIs, OpenProject analytics, OpenProject API v3, OpenProject REST API, Grafana Infinity plugin, Grafana JSON API, Grafana project management dashboard, work package overview, overdue tasks, unassigned tasks, stale tasks, backlog hygiene, backlog cleanup, task due dates, team workload, my tasks dashboard, project portfolio overview, project status report, management dashboard, Jira alternative reporting, open source project management, self-hosted project management, GDPR-friendly reporting, Projektmanagement Dashboard, Projektcontrolling, Arbeitspakete Auswertung, OpenProject Auswertung, OpenProject Berichte, Aufgabenübersicht, überfällige Aufgaben

## License

Apache License 2.0, see [LICENSE](LICENSE) and [NOTICE](NOTICE).
OpenProject is a trademark of OpenProject GmbH, Grafana is a trademark of Grafana Labs. This project is not affiliated with or endorsed by either.
