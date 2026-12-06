#!/bin/bash
set -e
     
# Update system packages
yum update -y --security
     
# Install Python 3 and pip
yum install -y python3 python3-pip
     
# Install boto3 for AWS SDK
pip3 install boto3
     
# Create application directory
mkdir -p /opt/backend-worker
     
# Create the Python worker application
cat > /opt/backend-worker/worker.py << 'EOF'
import boto3
import json
import time
from datetime import datetime, timezone
     
# Initialize AWS clients
# region_name example: 'us-west-1'
sqs = boto3.client('sqs', region_name='us-west-1')
dynamodb = boto3.resource('dynamodb', region_name='us-west-1')
     
# Configuration
# SQS QUEUE_URL example: 'https://sqs.us-west-1.amazonaws.com/669964677870/fila-registros-lucasbarretto'
# DYNAMODB TABLE_NAME example: 'tabela-registros-nome-sobrenome'
QUEUE_URL = 'https://sqs.us-west-1.amazonaws.com/669964677870/fila-registros-lucasbarretto'
TABLE_NAME = 'tabela-registros-lucasbarretto'
     
# Get DynamoDB table
table = dynamodb.Table(TABLE_NAME)
     
def process_message(message_body):
    """
    Process a message from SQS and store results in DynamoDB.
    
    Args:
        message_body: Dictionary containing requestId, data, and timestamp
    """
    print(f"Processing message with requestId: {message_body['requestId']}")
    
    # Store processed result in DynamoDB
    item = {
        'requestId': message_body['requestId'],
        'data': message_body['data'],
        'processedAt': datetime.now(timezone.utc).isoformat(),
        'status': 'processed'
    }
    
    table.put_item(Item=item)
    print(f"Successfully stored item in DynamoDB for requestId: {message_body['requestId']}")
     
def poll_queue():
    """
    Continuously poll SQS queue for messages and process them.
    """
    print(f"Starting worker - polling queue: {QUEUE_URL}")
    
    while True:
        try:
            # Receive messages from SQS queue
            response = sqs.receive_message(
                QueueUrl=QUEUE_URL,
                MaxNumberOfMessages=1,
                WaitTimeSeconds=20,
                VisibilityTimeout=30
            )
            
            if 'Messages' in response:
                for message in response['Messages']:
                    # Parse message body
                    message_body = json.loads(message['Body'])
                    
                    # Process the message
                    process_message(message_body)
                    
                    # Delete message from queue after successful processing
                    sqs.delete_message(
                        QueueUrl=QUEUE_URL,
                        ReceiptHandle=message['ReceiptHandle']
                    )
                    print(f"Message deleted from queue: {message['MessageId']}")
            else:
                print("No messages available")
                
        except Exception as e:
            print(f"Error processing message: {str(e)}")
            time.sleep(5)
     
if __name__ == '__main__':
    poll_queue()
EOF
     
# Create systemd service file
cat > /etc/systemd/system/backend-worker.service << 'EOF'
[Unit]
Description=Backend Worker Service
After=network.target
     
[Service]
Type=simple
User=root
WorkingDirectory=/opt/backend-worker
ExecStart=/usr/bin/python3 /opt/backend-worker/worker.py
Restart=always
RestartSec=10
     
[Install]
WantedBy=multi-user.target
EOF
     
# Enable and start the worker service
systemctl daemon-reload
systemctl enable backend-worker.service
systemctl start backend-worker.service
     
echo "Backend worker application installed and started successfully"