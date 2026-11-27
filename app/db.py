import mysql.connector
from config import MYSQL_CONFIG


def get_connection():
    """Return a connection to the project's MySQL database."""
    return mysql.connector.connect(**MYSQL_CONFIG)
