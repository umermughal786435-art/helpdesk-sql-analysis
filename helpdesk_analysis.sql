-- ============================================================
-- IT Helpdesk Ticket Analysis
-- Author: Umer Farooq
-- Tools: SQL (PostgreSQL compatible)
-- Description: Analysis of IT support tickets to identify
--              trends, SLA performance, and resolution efficiency
-- ============================================================


-- ============================================================
-- TABLE STRUCTURE (reference)
-- ============================================================
-- tickets(ticket_id, created_at, resolved_at, category, priority, status, assigned_agent, location)
-- categories: Hardware, Software, Network, Account, Other
-- priority: Low, Medium, High, Critical
-- status: Open, In Progress, Resolved, Escalated
-- ============================================================


-- ------------------------------------------------------------
-- 1. TOTAL TICKETS BY STATUS
--    Overview of current workload distribution
-- ------------------------------------------------------------
SELECT 
    status,
    COUNT(*) AS total_tickets,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM tickets
GROUP BY status
ORDER BY total_tickets DESC;


-- ------------------------------------------------------------
-- 2. TICKET VOLUME BY CATEGORY
--    Identify the most common types of incidents
-- ------------------------------------------------------------
SELECT 
    category,
    COUNT(*) AS total_tickets,
    ROUND(AVG(EXTRACT(EPOCH FROM (resolved_at - created_at)) / 3600), 2) AS avg_resolution_hours
FROM tickets
WHERE status = 'Resolved'
GROUP BY category
ORDER BY total_tickets DESC;


-- ------------------------------------------------------------
-- 3. SLA COMPLIANCE ANALYSIS
--    SLA targets: Critical=4h, High=8h, Medium=24h, Low=48h
-- ------------------------------------------------------------
SELECT
    priority,
    COUNT(*) AS total_tickets,
    SUM(CASE 
        WHEN priority = 'Critical' AND EXTRACT(EPOCH FROM (resolved_at - created_at))/3600 <= 4 THEN 1
        WHEN priority = 'High'     AND EXTRACT(EPOCH FROM (resolved_at - created_at))/3600 <= 8 THEN 1
        WHEN priority = 'Medium'   AND EXTRACT(EPOCH FROM (resolved_at - created_at))/3600 <= 24 THEN 1
        WHEN priority = 'Low'      AND EXTRACT(EPOCH FROM (resolved_at - created_at))/3600 <= 48 THEN 1
        ELSE 0
    END) AS sla_met,
    ROUND(SUM(CASE 
        WHEN priority = 'Critical' AND EXTRACT(EPOCH FROM (resolved_at - created_at))/3600 <= 4 THEN 1
        WHEN priority = 'High'     AND EXTRACT(EPOCH FROM (resolved_at - created_at))/3600 <= 8 THEN 1
        WHEN priority = 'Medium'   AND EXTRACT(EPOCH FROM (resolved_at - created_at))/3600 <= 24 THEN 1
        WHEN priority = 'Low'      AND EXTRACT(EPOCH FROM (resolved_at - created_at))/3600 <= 48 THEN 1
        ELSE 0
    END) * 100.0 / COUNT(*), 2) AS sla_compliance_pct
FROM tickets
WHERE status = 'Resolved'
GROUP BY priority
ORDER BY CASE priority WHEN 'Critical' THEN 1 WHEN 'High' THEN 2 WHEN 'Medium' THEN 3 ELSE 4 END;


-- ------------------------------------------------------------
-- 4. DAILY TICKET VOLUME (last 30 days)
--    Identify peak days and workload patterns
-- ------------------------------------------------------------
SELECT
    DATE(created_at) AS ticket_date,
    COUNT(*) AS tickets_created,
    SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) AS tickets_resolved
FROM tickets
WHERE created_at >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY DATE(created_at)
ORDER BY ticket_date;


-- ------------------------------------------------------------
-- 5. AVERAGE RESOLUTION TIME BY PRIORITY
--    Measure team efficiency per urgency level
-- ------------------------------------------------------------
SELECT
    priority,
    COUNT(*) AS resolved_tickets,
    ROUND(AVG(EXTRACT(EPOCH FROM (resolved_at - created_at)) / 3600), 2) AS avg_hours,
    ROUND(MIN(EXTRACT(EPOCH FROM (resolved_at - created_at)) / 3600), 2) AS min_hours,
    ROUND(MAX(EXTRACT(EPOCH FROM (resolved_at - created_at)) / 3600), 2) AS max_hours
FROM tickets
WHERE status = 'Resolved'
GROUP BY priority
ORDER BY avg_hours ASC;


-- ------------------------------------------------------------
-- 6. ESCALATION RATE BY CATEGORY
--    Find which issue types get escalated most often
-- ------------------------------------------------------------
SELECT
    category,
    COUNT(*) AS total_tickets,
    SUM(CASE WHEN status = 'Escalated' THEN 1 ELSE 0 END) AS escalated,
    ROUND(SUM(CASE WHEN status = 'Escalated' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS escalation_rate_pct
FROM tickets
GROUP BY category
ORDER BY escalation_rate_pct DESC;


-- ------------------------------------------------------------
-- 7. AGENT PERFORMANCE SUMMARY
--    Compare resolution speed and volume per agent
-- ------------------------------------------------------------
SELECT
    assigned_agent,
    COUNT(*) AS total_assigned,
    SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) AS resolved,
    ROUND(AVG(EXTRACT(EPOCH FROM (resolved_at - created_at)) / 3600), 2) AS avg_resolution_hours,
    ROUND(SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS resolution_rate_pct
FROM tickets
WHERE assigned_agent IS NOT NULL
GROUP BY assigned_agent
ORDER BY resolution_rate_pct DESC;


-- ------------------------------------------------------------
-- 8. TICKETS BY LOCATION / OFFICE
--    Identify sites with highest incident volume
-- ------------------------------------------------------------
SELECT
    location,
    COUNT(*) AS total_tickets,
    ROUND(AVG(EXTRACT(EPOCH FROM (resolved_at - created_at)) / 3600), 2) AS avg_resolution_hours,
    SUM(CASE WHEN priority IN ('High', 'Critical') THEN 1 ELSE 0 END) AS high_priority_tickets
FROM tickets
WHERE status = 'Resolved'
GROUP BY location
ORDER BY total_tickets DESC;


-- ------------------------------------------------------------
-- 9. OPEN TICKETS OLDER THAN 48 HOURS (unresolved backlog)
--    Flag tickets at risk of SLA breach
-- ------------------------------------------------------------
SELECT
    ticket_id,
    created_at,
    category,
    priority,
    assigned_agent,
    ROUND(EXTRACT(EPOCH FROM (NOW() - created_at)) / 3600, 1) AS hours_open
FROM tickets
WHERE status IN ('Open', 'In Progress')
  AND created_at < NOW() - INTERVAL '48 hours'
ORDER BY hours_open DESC;


-- ------------------------------------------------------------
-- 10. MONTHLY TREND — ticket volume and resolution rate
--     Track improvement over time
-- ------------------------------------------------------------
SELECT
    TO_CHAR(created_at, 'YYYY-MM') AS month,
    COUNT(*) AS total_tickets,
    SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) AS resolved,
    ROUND(SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS resolution_rate_pct
FROM tickets
GROUP BY TO_CHAR(created_at, 'YYYY-MM')
ORDER BY month;
