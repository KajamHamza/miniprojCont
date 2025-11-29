from flask import Flask, request, jsonify
from flask_cors import CORS
import psycopg2
import os

app = Flask(__name__)
CORS(app)

# Database connection
def get_db_connection():
    conn = psycopg2.connect(
        host=os.environ.get('DB_HOST', 'localhost'),
        database=os.environ.get('DB_NAME', 'notesdb'),
        user=os.environ.get('DB_USER', 'postgres'),
        password=os.environ.get('DB_PASSWORD', 'password')
    )
    return conn

@app.route('/notes', methods=['GET'])
def get_notes():
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute('CREATE TABLE IF NOT EXISTS notes (id SERIAL PRIMARY KEY, content TEXT);')
    conn.commit()
    cur.execute('SELECT * FROM notes;')
    notes = cur.fetchall()
    cur.close()
    conn.close()
    return jsonify([{'id': n[0], 'content': n[1]} for n in notes])

@app.route('/add', methods=['POST'])
def add_note():
    content = request.json['content']
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute('INSERT INTO notes (content) VALUES (%s)', (content,))
    conn.commit()
    cur.close()
    conn.close()
    return jsonify({'status': 'success'}), 201

@app.route('/delete/<int:id>', methods=['DELETE'])
def delete_note(id):
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute('DELETE FROM notes WHERE id = %s', (id,))
    conn.commit()
    cur.close()
    conn.close()
    return jsonify({'status': 'deleted'}), 200

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
