import json

def lambda_handler(event, context):
    """
    A simple handler that returns a greeting.
    """
    print("Received event: " + str(event))
    
    return {
        'statusCode': 200,
        'body': json.dumps('Hello from the deployed Python Lambda!')
    }
