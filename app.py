from flask import Flask, request, jsonify
from flask_cors import CORS
import mysql.connector
from mysql.connector import Error

app = Flask(__name__)
CORS(app)  # 允许跨域（React本地开发）

# 数据库连接配置
db_config = {
    'host': 'localhost',
    'user': 'root',  # 替换为你的MySQL用户
    'password': 'your_password',  # 替换为密码
    'database': 'audit_tool'
}

def get_db_connection():
    try:
        conn = mysql.connector.connect(**db_config)
        return conn
    except Error as e:
        print(f"Error connecting to MySQL: {e}")
        return None

# 创建项目
@app.route('/projects', methods=['POST'])
def create_project():
    data = request.json
    conn = get_db_connection()
    if conn:
        cursor = conn.cursor()
        query = "INSERT INTO projects (name, unit, start_date) VALUES (%s, %s, %s)"
        cursor.execute(query, (data['name'], data['unit'], data['start_date']))
        conn.commit()
        project_id = cursor.lastrowid
        # 自动生成步骤模板（基于流程图简化示例）
        steps = [
            ('审计准备段', '确定审计范围和类型', '输出审计计划书', data['start_date']),
            ('审计准备段', '组建审计组', '输出审计小组通知', data['start_date'])
            # 添加更多步骤...
        ]
        for step in steps:
            cursor.execute(
                "INSERT INTO steps (project_id, stage, step_name, description, due_date) VALUES (%s, %s, %s, %s, %s)",
                (project_id, *step)
            )
        conn.commit()
        cursor.close()
        conn.close()
        return jsonify({'id': project_id}), 201
    return jsonify({'error': 'DB connection failed'}), 500

# 获取项目列表
@app.route('/projects', methods=['GET'])
def get_projects():
    conn = get_db_connection()
    if conn:
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM projects")
        projects = cursor.fetchall()
        cursor.close()
        conn.close()
        return jsonify(projects)
    return jsonify({'error': 'DB connection failed'}), 500

# 获取项目步骤
@app.route('/projects/<int:project_id>/steps', methods=['GET'])
def get_steps(project_id):
    conn = get_db_connection()
    if conn:
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM steps WHERE project_id = %s", (project_id,))
        steps = cursor.fetchall()
        cursor.close()
        conn.close()
        return jsonify(steps)
    return jsonify({'error': 'DB connection failed'}), 500

# 更新步骤状态
@app.route('/steps/<int:step_id>', methods=['PUT'])
def update_step(step_id):
    data = request.json
    conn = get_db_connection()
    if conn:
        cursor = conn.cursor()
        query = "UPDATE steps SET status = %s, completed_at = NOW() WHERE id = %s"
        cursor.execute(query, (data['status'], step_id))
        conn.commit()
        cursor.close()
        conn.close()
        return jsonify({'success': True})
    return jsonify({'error': 'DB connection failed'}), 500

if __name__ == '__main__':
    app.run(debug=True)