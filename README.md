# IT Helpdesk Ticket Analysis — SQL Project

## Overview

SQL analysis of an IT helpdesk ticketing system to identify performance trends, SLA compliance, and resolution efficiency. Based on real-world experience managing technical support incidents at corporate and BPO environments in Barcelona.

## Objectives

- Measure SLA compliance across priority levels
- Identify the most common incident categories
- Detect unresolved ticket backlog at risk of breach
- Analyse agent performance and resolution rates
- Track monthly trends in ticket volume

## Tools Used

- SQL (PostgreSQL syntax)
- Concepts: aggregations, window functions, CASE statements, date/time calculations, subqueries

## Queries Included

| # | Query | Purpose |
|---|-------|---------|
| 1 | Tickets by status | Workload overview |
| 2 | Volume by category | Most common incidents |
| 3 | SLA compliance | Performance vs targets |
| 4 | Daily ticket volume | Peak day identification |
| 5 | Resolution time by priority | Efficiency measurement |
| 6 | Escalation rate by category | Problem area detection |
| 7 | Agent performance | Team comparison |
| 8 | Tickets by location | Site-level analysis |
| 9 | Open backlog >48h | SLA breach risk |
| 10 | Monthly trend | Progress over time |

## Dataset Structure

```sql
tickets(
  ticket_id       INT,
  created_at      TIMESTAMP,
  resolved_at     TIMESTAMP,
  category        VARCHAR,   -- Hardware, Software, Network, Account, Other
  priority        VARCHAR,   -- Low, Medium, High, Critical
  status          VARCHAR,   -- Open, In Progress, Resolved, Escalated
  assigned_agent  VARCHAR,
  location        VARCHAR
)
```

## SLA Targets Used

| Priority | Target Resolution Time |
|----------|----------------------|
| Critical | 4 hours |
| High | 8 hours |
| Medium | 24 hours |
| Low | 48 hours |

## Key Insights This Analysis Enables

- Which incident category has the worst SLA compliance
- Which agents resolve tickets fastest
- Which office locations generate the most high-priority tickets
- Whether ticket volume is increasing or decreasing month over month

## Author

**Umer Farooq** — IT Support Specialist & Data Analyst  
Barcelona, Spain  
[LinkedIn](https://www.linkedin.com/in/umer-mughal-a047762b0)
