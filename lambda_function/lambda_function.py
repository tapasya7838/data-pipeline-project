import boto3
import pandas as pd
import requests
import io

def lambda_handler(event, context):
    s3 = boto3.client('s3')
    bucket = 'tapasya-data-pipeline-bucket-updated'

    # CSV Source
    csv_url = 'https://raw.githubusercontent.com/mwaskom/seaborn-data/master/iris.csv'
    df_csv = pd.read_csv(csv_url)
    csv_buffer = io.StringIO()
    df_csv.to_csv(csv_buffer, index=False)
    s3.put_object(Bucket=bucket, Key='dataset1.csv', Body=csv_buffer.getvalue())

    # JSON Source
    json_url = 'https://api.nobelprize.org/v1/laureate.json'
    response = requests.get(json_url)
    df_json = pd.DataFrame(response.json()['laureates'])
    json_buffer = io.StringIO()
    df_json.to_csv(json_buffer, index=False)
    s3.put_object(Bucket=bucket, Key='dataset2.csv', Body=json_buffer.getvalue())

    return {'status': 'success'}