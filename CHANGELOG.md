# Changelog

## Unreleased

- README: keywords section for search
- New dashboard **Dates & deadlines**: overdue by age, due in 7/30 days, start passed but still “New”, incomplete schedules, duration over 90 days, matrices per project and assignee, work packages active in the time range
- Click-through: key figures, bars, pie slices and matrix cells open the new **Details** dashboard with exactly those work packages (incl. “(nobody)” and without subprojects for project groups); *Reset filters* button in the header
- Time picker in all dashboards, with a **Time range applies to** variable: no filter (default), due date, start date, active in range, created, updated
- Tables show start and due date; column order fixed; “(nobody)” only in person columns; matrices show 0 instead of empty cells

## 1.0.0 – 2026-12-07

First public release by ITOM Group.

- Three linked dashboards: Work packages, Data quality & housekeeping, My tasks
- Datasource and OpenProject URL as import inputs
- Status and priority selected by name through hidden regex variables, so no instance-specific IDs
- Tested with Grafana 13.2.4, Infinity 4.1.3 and 4.1.8, OpenProject 17
