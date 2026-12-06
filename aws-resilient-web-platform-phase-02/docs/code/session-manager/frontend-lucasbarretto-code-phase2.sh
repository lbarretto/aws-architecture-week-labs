import json
import boto3
from datetime import datetime, timezone
from flask import Flask, request, render_template_string
import uuid
import os

app = Flask(__name__)

# Cliente SSM com região modificar a região utilizado atualmente
ssm = boto3.client('ssm', region_name='us-west-1')

def get_parameter(name):
    response = ssm.get_parameter(
        Name=name,
        WithDecryption=True
    )
    return response['Parameter']['Value']

# Substitua <SeuNome> pelo nome utilizado na criação dos parâmetros
region = get_parameter('/projeto/lucasbarretto/region')
QUEUE_URL = get_parameter('/projeto/lucasbarretto/sqs/queue-url')

sqs_client = boto3.client('sqs', region_name=region)

HTML_TEMPLATE = '''
<!DOCTYPE html>
<html>
<head>
<title>Frontend Web Application</title>
<style>
body {
 font-family: Arial, sans-serif;
 max-width: 600px;
 margin: 50px auto;
 padding: 20px;
 background-color: #f5f5f5;
}
.container {
 background-color: white;
 padding: 30px;
 border-radius: 8px;
 box-shadow: 0 2px 4px rgba(0,0,0,0.1);
}
h1 {
 color: #333;
 text-align: center;
}
form {
 margin-top: 20px;
}
label {
 display: block;
 margin-bottom: 5px;
 color: #666;
}
input[type="text"] {
 width: 100%;
 padding: 10px;
 margin-bottom: 20px;
 border: 1px solid #ddd;
 border-radius: 4px;
 box-sizing: border-box;
}
button {
 width: 100%;
 padding: 12px;
 background-color: #007bff;
 color: white;
 border: none;
 border-radius: 4px;
 cursor: pointer;
 font-size: 16px;
}
button:hover {
 background-color: #0056b3;
}
.message {
 margin-top: 20px;
 padding: 15px;
 border-radius: 4px;
 text-align: center;
}
.success {
 background-color: #d4edda;
 color: #155724;
 border: 1px solid #c3e6cb;
}
.error {
 background-color: #f8d7da;
 color: #721c24;
 border: 1px solid #f5c6cb;
}
</style>
</head>
<body>
<div class="container">
<h1>Frontend Web Application</h1>
<p style="text-align: center; color: #666;">
Submit data to process via SQS queue
</p>

<form method="POST" action="/submit">
<label for="data">Enter your data:</label>
<input type="text" id="data" name="data" required
placeholder="Enter any text to process">
<button type="submit">Submit Request</button>
</form>

{% if message %}
<div class="message {{ message_type }}">
{{ message }}
</div>
{% endif %}

</div>
</body>
</html>
'''

@app.route('/')
def index():
    return render_template_string(HTML_TEMPLATE)

@app.route('/submit', methods=['POST'])
def submit():
    data = request.form.get('data', '').strip()

    if not data:
        return render_template_string(
            HTML_TEMPLATE,
            message="Please enter some data.",
            message_type="error"
        )

    request_id = str(uuid.uuid4())

    message_payload = {
        'requestId': request_id,
        'data': data,
        'timestamp': datetime.now(timezone.utc).isoformat()
    }

    try:
        sqs_client.send_message(
            QueueUrl=QUEUE_URL,
            MessageBody=json.dumps(message_payload)
        )

        return render_template_string(
            HTML_TEMPLATE,
            message=f"Request submitted successfully! ID: {request_id}",
            message_type="success"
        )

    except Exception as e:
        return render_template_string(
            HTML_TEMPLATE,
            message=f"Error submitting request: {str(e)}",
            message_type="error"
        )

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=80, debug=False)