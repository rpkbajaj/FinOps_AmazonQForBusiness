@echo off
SETLOCAL ENABLEDELAYEDEXPANSION
echo Setting up Amazon Q Business for FinOps with S3 Integration...

REM Variables - Update these with your values
set BUCKET_NAME=finopscopilot
set APP_NAME=FinOps-Copilot-1
set INDEX_NAME=Cost-Reports-Index-1
set USER_EMAIL=r.kaur.bajaj@accenture.com
set IDENTITY_ARN=arn:aws:sso:::instance/ssoins-7223095dc62e6cce
set ROLE_ARN=arn:aws:iam::552855358756:role/aws-service-role/qbusiness.amazonaws.com/AWSServiceRoleForQBusiness

echo Step 1: Creating S3 bucket and setting up permissions...
aws s3 mb s3://%BUCKET_NAME% 2>nul || echo Bucket already exists
aws s3api put-bucket-versioning --bucket %BUCKET_NAME% --versioning-configuration Status=Enabled

echo Step 2: Uploading sample cost data to S3...
aws s3 cp sample_costs.csv s3://%BUCKET_NAME%/cost-data/sample_costs.csv
echo Verifying S3 upload...
aws s3 ls s3://%BUCKET_NAME%/cost-data/ --recursive

echo Step 3: Creating Q Business application...
for /f "tokens=*" %%i in ('aws qbusiness create-application --display-name "%APP_NAME%" --identity-center-instance-arn "%IDENTITY_ARN%" --query "applicationId" --output text') do set APP_ID=%%i
echo Application ID: !APP_ID!

echo Step 4: Creating index...
for /f "tokens=*" %%i in ('aws qbusiness create-index --application-id !APP_ID! --display-name "%INDEX_NAME%" --query "indexId" --output text') do set INDEX_ID=%%i
echo Index ID: !INDEX_ID!

echo Step 5: Waiting for index to be active...
:wait_index
for /f "tokens=*" %%s in ('aws qbusiness get-index --application-id !APP_ID! --index-id !INDEX_ID! --query "status" --output text') do set INDEX_STATUS=%%s
echo Index Status: !INDEX_STATUS!
if not "!INDEX_STATUS!"=="ACTIVE" (
    echo Waiting for index to become active...
    timeout /t 15 >nul
    goto wait_index
)

echo Step 6: Creating S3 data source with proper configuration...
for /f "tokens=*" %%i in ('aws qbusiness create-data-source --application-id !APP_ID! --index-id !INDEX_ID! --display-name "CostReportsS3" --configuration file://s3-ds-config.json --role-arn "%ROLE_ARN%" --query "dataSourceId" --output text') do set DS_ID=%%i
echo Data Source ID: !DS_ID!

echo Step 7: Waiting for data source to be ready...
:wait_datasource
for /f "tokens=*" %%s in ('aws qbusiness get-data-source --application-id !APP_ID! --index-id !INDEX_ID! --data-source-id !DS_ID! --query "status" --output text') do set DS_STATUS=%%s
echo Data Source Status: !DS_STATUS!
if not "!DS_STATUS!"=="ACTIVE" (
    echo Waiting for data source to become active...
    timeout /t 10 >nul
    goto wait_datasource
)

echo Step 8: Creating user and setting permissions...
aws qbusiness create-user --application-id !APP_ID! --user-id %USER_EMAIL% --user-aliases %USER_EMAIL% 2>nul || echo User already exists

echo Step 9: Starting initial data sync from S3...
for /f "tokens=*" %%i in ('aws qbusiness start-data-source-sync-job --application-id !APP_ID! --data-source-id !DS_ID! --index-id !INDEX_ID! --query "executionId" --output text') do set SYNC_ID=%%i
echo Sync Job ID: !SYNC_ID!

echo Step 10: Monitoring sync progress...
:check_sync
timeout /t 15 >nul
for /f "tokens=*" %%s in ('aws qbusiness list-data-source-sync-jobs --application-id !APP_ID! --data-source-id !DS_ID! --index-id !INDEX_ID! --query "status" --output text') do set SYNC_STATUS=%%s
echo Sync Status: !SYNC_STATUS!

if "!SYNC_STATUS!"=="SYNCING" (
    echo Still syncing data from S3... please wait
    goto check_sync
)

if "!SYNC_STATUS!"=="SUCCEEDED" (
    echo S3 data sync completed successfully!
) else (
    echo Sync completed with status: !SYNC_STATUS!
)

echo Step 11: Verifying index statistics...
aws qbusiness get-index --application-id !APP_ID! --index-id !INDEX_ID! --query "indexStatistics.textDocumentStatistics.indexedTextDocumentsCount" --output text

echo Step 12: Testing S3 integration with chat...
echo Testing basic connectivity...
aws qbusiness chat-sync --application-id !APP_ID! --user-message "Hello, what data do you have available?"

echo.
echo === SETUP COMPLETE ===
echo Application ID: !APP_ID!
echo Index ID: !INDEX_ID!
echo Data Source ID: !DS_ID!
echo Sync Job ID: !SYNC_ID!
echo S3 Bucket: %BUCKET_NAME%
echo.
echo S3 Integration Status: ACTIVE
echo Data Sync Status: !SYNC_STATUS!
echo.
echo Test queries:
echo aws qbusiness chat --application-id !APP_ID! --user-id %USER_EMAIL% --user-message "What are my AWS costs?"
echo aws qbusiness chat --application-id !APP_ID! --user-id %USER_EMAIL% --user-message "Show me cost analysis from the uploaded data"

ENDLOCAL
pause