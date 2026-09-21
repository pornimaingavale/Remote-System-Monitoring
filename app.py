"""
Remote System Monitoring & Incident Management Tool
Application entry point. Wires up Flask, Flask-Login, MySQL, and all blueprints.
"""
import os
from flask import Flask
from flask_login import LoginManager
from config import Config
from utils.db import close_db
from models.user import User

from routes.auth_routes import auth_bp
from routes.main_routes import main_bp
from routes.incident_routes import incident_bp
from routes.monitor_routes import monitor_bp
from routes.report_routes import report_bp
from routes.user_routes import user_bp


def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)

    # ---- Login manager setup ----
    login_manager = LoginManager()
    login_manager.login_view = 'auth.login'
    login_manager.login_message = 'Please log in to access this page.'
    login_manager.init_app(app)

    @login_manager.user_loader
    def load_user(user_id):
        return User.get_by_id(user_id)

    # ---- Register blueprints ----
    app.register_blueprint(auth_bp)
    app.register_blueprint(main_bp)
    app.register_blueprint(incident_bp)
    app.register_blueprint(monitor_bp)
    app.register_blueprint(report_bp)
    app.register_blueprint(user_bp)

    # ---- Teardown ----
    app.teardown_appcontext(close_db)

    # ---- Template filters ----
    @app.template_filter('status_color')
    def status_color(status):
        mapping = {
            'Open': 'badge-blue', 'In Progress': 'badge-yellow', 'On Hold': 'badge-gray',
            'Resolved': 'badge-green', 'Closed': 'badge-dark',
            'Healthy': 'badge-green', 'Warning': 'badge-yellow', 'Down': 'badge-red',
        }
        return mapping.get(status, 'badge-gray')

    @app.template_filter('priority_color')
    def priority_color(priority):
        mapping = {'Low': 'badge-green', 'Medium': 'badge-blue', 'High': 'badge-yellow', 'Critical': 'badge-red'}
        return mapping.get(priority, 'badge-gray')

    # ---- Error handlers ----
    @app.errorhandler(403)
    def forbidden(e):
        return "403 Forbidden: You don't have permission to access this resource.", 403

    @app.errorhandler(404)
    def not_found(e):
        return "404 Not Found: The page you requested does not exist.", 404

    @app.errorhandler(500)
    def server_error(e):
        return "500 Internal Server Error: Something went wrong on our end.", 500

    return app


app = create_app()

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
