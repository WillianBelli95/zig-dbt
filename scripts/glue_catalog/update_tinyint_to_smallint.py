import boto3
import pandas
import json

glue = boto3.client('glue')

glue_get_tables = glue.get_tables(
    DatabaseName='zigpay-datalake-glue-datacatalog-database',
    MaxResults=100
)
glue_tables = glue_get_tables['TableList']
count = 1
while glue_get_tables.get('NextToken') is not None:
    print('Requesting page:', count)
    count += 1
    glue_get_tables = glue.get_tables(
        DatabaseName='zigpay-datalake-glue-datacatalog-database',
        MaxResults=100,
        NextToken=glue_get_tables['NextToken']
    )
    glue_tables += glue_get_tables['TableList']

df_glue_tables = pandas.DataFrame(glue_tables)
df_net_tables = df_glue_tables[df_glue_tables['Name'].str.contains('lnd_net')].reset_index(drop=True).copy(deep=True)

t = 0
df_to_update = pandas.DataFrame(None)
while t < len(df_net_tables.index):
    fl_to_update = False
    col = 0
    while col < len(df_net_tables.iloc[t]['StorageDescriptor']['Columns']):
        if df_net_tables.iloc[t]['StorageDescriptor']['Columns'][col]['Type'] == 'tinyint':
            df_net_tables.iloc[t]['StorageDescriptor']['Columns'][col]['Type'] = 'smallint'
            df_net_tables.iloc[t]['StorageDescriptor']['Columns'][col]['Comment'] = 'Altered by script'
            print('found in:', df_net_tables.iloc[t]['Name'] + '.' + df_net_tables.iloc[t]['StorageDescriptor']['Columns'][col]['Name'])
            fl_to_update = True
        col += 1

    if fl_to_update:
        df_to_update = df_to_update.append(df_net_tables.iloc[t])
    t += 1

t = 0
while t < len(df_to_update.index):
    TableInput = json.loads(df_to_update.iloc[t].to_json())
    for k in ['DatabaseName', 'CreatedBy', 'IsRegisteredWithLakeFormation', 'CatalogId', 'LastAccessTime', 'CreateTime', 'UpdateTime', 'VersionId']:
        TableInput.pop(k)
    response = glue.update_table(
        DatabaseName='zigpay-datalake-glue-datacatalog-database',
        TableInput=TableInput
    )
    t += 1
    print(TableInput['Name'], response['ResponseMetadata']['HTTPStatusCode'])
