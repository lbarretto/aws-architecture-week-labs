import boto3
import json
import time
from datetime import datetime, timezone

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
TABLE_NAME = get_parameter('/projeto/lucasbarretto/dynamodb/table-name')

sqs = boto3.client('sqs', region_name=region)
dynamodb = boto3.resource('dynamodb', region_name=region)
table = dynamodb.Table(TABLE_NAME)

def process_message(message_body):
    print(f"Processing message with requestId: {message_body['requestId']}")
    item = {
        'requestId': message_body['requestId'],
        'data': message_body['data'],
        'processedAt': datetime.now(timezone.utc).isoformat(),
        'status': 'processed'
    }
    table.put_item(Item=item)
    print(
        f"Successfully stored item in DynamoDB "
        f"for requestId: {message_body['requestId']}"
    )

def poll_queue():
    print(f"Starting worker polling queue: {QUEUE_URL}")
    while True:
        try:
            response = sqs.receive_message(
                QueueUrl=QUEUE_URL,
                MaxNumberOfMessages=1,
                WaitTimeSeconds=20,
                VisibilityTimeout=30
            )
            if 'Messages' in response:
                for message in response['Messages']:
                    message_body = json.loads(message['Body'])
                    process_message(message_body)
                    sqs.delete_message(
                        QueueUrl=QUEUE_URL,
                        ReceiptHandle=message['ReceiptHandle']
                    )
                    print(
                        f"Message deleted from queue: "
                        f"{message['MessageId']}"
                    )
            else:
                print("No messages available")
        except Exception as e:
            print(f"Error processing message: {str(e)}")
            time.sleep(5)

if __name__ == '__main__':
    poll_queue()