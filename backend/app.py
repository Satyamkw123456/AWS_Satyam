import os
from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)

# Enable CORS so the Express frontend (running on a different port) can talk to this backend
CORS(app)


@app.route('/', methods=['GET'])
def home():
    return jsonify({"message": "Flask Backend is running!"}), 200


@app.route('/health', methods=['GET'])
def health():
    return jsonify({"status": "healthy"}), 200


@app.route('/submit', methods=['POST'])
def submit():
    # Accept either JSON (from axios/fetch) or standard HTML form data
    if request.is_json:
        data = request.get_json()
    else:
        data = request.form.to_dict()

    # Extract fields (adjust these keys if your form has different field names)
    name = data.get('name')
    email = data.get('email')

    if not name or not email:
        return jsonify({"error": "Both 'name' and 'email' are required."}), 400

    # Process the data (here we return a structured confirmation)
    response_data = {
        "status": "success",
        "message": f"Data received successfully for {name}!",
        "received_data": {
            "name": name,
            "email": email
        }
    }
    return jsonify(response_data), 200


if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    debug = os.environ.get('FLASK_DEBUG', 'false').lower() == 'true'
    # host="0.0.0.0" is REQUIRED for EC2 and Docker/ECS so external clients or containers can reach this server
    app.run(host='0.0.0.0', port=port, debug=debug)