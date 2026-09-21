# Remote System Monitoring & Incident Management Tool

A full-stack web app for IT/Technical Support teams to monitor server health
and manage technical incidents end-to-end — built with **Flask**, **MySQL**,
and vanilla **HTML/CSS/JS**.

Built as a portfolio project to demonstrate: application monitoring, incident
management, troubleshooting workflows, root cause documentation, ticket
assignment, log management, dashboarding, reporting, and secure CRUD
operations — core skills for a Technical Support Engineer role.

## Features

- Secure login with role-based access (Admin / Support Engineer)
- Dashboard with live KPI cards (open/in-progress/resolved incidents, critical
  alerts, online/offline systems, avg resolution time, active engineers)
- Full incident lifecycle: create, assign, update status, add notes, resolve,
  close, delete (admin), with screenshot upload
- Searchable, filterable, sortable, paginated incident list
- Incident timeline/history (created → assigned → status changes → notes →
  resolved → closed)
- Simulated remote system monitoring (CPU / RAM / Disk / Ping / Uptime) for
  six systems (App Server, DB Server, Email Server, Auth Server, Backup
  Server, API Gateway), auto-refreshing every 8 seconds
- Automatic alert generation when CPU > 90%, RAM > 90%, Disk > 95%, or a
  system goes offline
- Reports & analytics: by priority, department, category, month, and
  engineer performance
- Admin user management (add/deactivate/delete users)
- Full audit trail via `activity_logs` table (login, logout, incident
  created, status updated, etc.)

## Tech Stack

- **Backend:** Python 3 + Flask (modular blueprint architecture)
- **Database:** MySQL
- **Frontend:** HTML5, CSS3 (custom, responsive, no framework), vanilla JS
- **Auth:** Flask-Login + Werkzeug password hashing

## Folder Structure

```
Remote-System-Monitor/
├── app.py                 # App factory, blueprint registration
├── config.py               # Environment-based configuration
├── requirements.txt
├── database.sql            # Full schema + seed data
├── .env.example
├── models/
│   └── user.py              # User model (Flask-Login UserMixin)
├── routes/
│   ├── auth_routes.py        # Login/logout
│   ├── main_routes.py        # Landing page, dashboard
│   ├── incident_routes.py    # Incident CRUD, search/filter
│   ├── monitor_routes.py     # System monitor + AJAX refresh API
│   ├── report_routes.py      # Analytics/reports
│   └── user_routes.py        # Admin user management
├── services/
│   ├── monitor_service.py    # Simulated monitoring + alert engine
│   └── incident_service.py   # Incident business logic, timeline logging
├── utils/
│   ├── db.py                  # MySQL connection helper
│   ├── activity_logger.py     # Audit log writer
│   ├── decorators.py          # @admin_required
│   └── seed.py                 # Resets demo user passwords correctly
├── templates/               # Jinja2 HTML templates
├── static/
│   ├── css/style.css
│   ├── js/monitor.js
│   └── images/screenshots/   # Uploaded incident screenshots
└── screenshots/              # App screenshots for this README
```

## Requirements

- Python 3.9+
- MySQL Server 8.0+
- `pip` / virtualenv

## Installation & Setup

1. **Clone / extract the project**, then create a virtual environment:
   ```
   python -m venv venv
   source venv/bin/activate      # Windows: venv\Scripts\activate
   ```

2. **Install dependencies:**
   ```
   pip install -r requirements.txt
   ```

3. **Create the database:**
   ```
   mysql -u root -p < database.sql
   ```
   This creates `remote_monitor_db` with all tables and seed data
   (departments, categories, demo users, systems, sample incidents).

4. **Configure environment variables:**
   ```
   cp .env.example .env
   ```
   Edit `.env` and set your MySQL credentials.

5. **Set demo user passwords** (the SQL file inserts placeholder hashes;
   this script writes correct ones):
   ```
   python utils/seed.py
   ```
   This sets the password `password123` for `admin`, `jcarter`, and
   `psharma`.

6. **Run the app:**
   ```
   python app.py
   ```
   Visit `http://localhost:5000`.

7. **Login:**
   - Admin: `admin` / `password123`
   - Support Engineer: `jcarter` / `password123`

## Database Import Notes

If you only want to recreate tables without sample data, strip the
`INSERT INTO` statements from `database.sql` before importing.

## Screenshots

Add your own screenshots of the running app to the `/screenshots` folder
(dashboard, incident list, monitor page, reports) before publishing to
GitHub/resume — this folder is included but intentionally left empty for you
to fill in.

## Future Enhancements

- Real server monitoring via SSH/SNMP/agents instead of simulation
- Email/SMS notifications on critical alerts
- SLA tracking and breach warnings
- Role-based dashboard widgets
- REST API + API key auth for external integrations
- Dark mode UI toggle
- Export reports to PDF/Excel

## License

Free to use for portfolio/resume purposes.
