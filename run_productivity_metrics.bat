@echo off
SETLOCAL ENABLEDELAYEDEXPANSION
echo FinOps Copilot Productivity Metrics Runner...

REM Variables
set APP_ID=c99df9d1-220d-4c0d-baa9-c616fe2a13b0
set USER_EMAIL=r.kaur.bajaj@accenture.com
set PROFILE=qbusiness-sso

echo Step 1: Installing required Python packages...
pip install boto3 matplotlib pandas seaborn 2>nul || echo Some packages may already be installed

echo Step 2: Running productivity metrics collection...
python productivity_metrics.py

echo Step 3: Generating productivity dashboard...
python productivity_dashboard.py

echo Step 4: Creating sample metrics for demo...
echo Running sample productivity tracking...

REM Create sample data for demonstration
python -c "
import json
from datetime import datetime, timedelta
import random

# Generate sample metrics
metrics = []
base_time = datetime.now() - timedelta(days=7)

queries = [
    'What are my top AWS costs this month?',
    'Show me EC2 optimization opportunities',
    'Generate cost report for last quarter',
    'Which services are over budget?',
    'Forecast next month spending',
    'Show me unused resources',
    'Cost breakdown by department',
    'Identify cost anomalies'
]

query_types = ['cost_analysis', 'optimization', 'reporting', 'forecasting']

for i in range(50):
    timestamp = base_time + timedelta(hours=random.randint(0, 168))
    metrics.append({
        'timestamp': timestamp.isoformat(),
        'user_id': 'r.kaur.bajaj@accenture.com',
        'query': random.choice(queries),
        'response_time_seconds': random.uniform(1.5, 4.0),
        'success': random.choice([True, True, True, False]),  # 75% success rate
        'query_type': random.choice(query_types)
    })

with open('finops_productivity_metrics.json', 'w') as f:
    json.dump(metrics, f, indent=2)

print('Sample metrics generated')
"

echo Step 5: Generating final dashboard with sample data...
python productivity_dashboard.py

echo Step 6: Creating productivity summary...
echo.
echo === FINOPS COPILOT PRODUCTIVITY METRICS ===
echo.
echo Key Metrics Tracked:
echo - Query response times
echo - Success rates
echo - Query type classification
echo - Time savings vs manual analysis
echo - Cost savings calculations
echo - ROI measurements
echo.
echo Generated Files:
echo - finops_productivity_metrics.json (raw metrics)
echo - finops_roi_report.json (ROI analysis)
echo - finops_productivity_dashboard.png (visual dashboard)
echo - finops_metrics.csv (exportable data)
echo.
echo Usage Examples:
echo.
echo Track a query:
echo python -c "from productivity_metrics import FinOpsProductivityMetrics; m=FinOpsProductivityMetrics('%APP_ID%'); m.track_query_metrics('%USER_EMAIL%', 'What are my costs?', 2.5, True)"
echo.
echo Generate report:
echo python -c "from productivity_metrics import FinOpsProductivityMetrics; m=FinOpsProductivityMetrics('%APP_ID%'); print(m.get_productivity_report())"

echo.
echo === PRODUCTIVITY BENEFITS ===
echo.
echo Manual Cost Analysis (per query):
echo - Time: 15-30 minutes
echo - Cost: $18-37 (at $75/hour analyst rate)
echo - Accuracy: Variable
echo.
echo FinOps Copilot (per query):
echo - Time: 2-5 seconds
echo - Cost: $0.10-0.25 (compute only)
echo - Accuracy: Consistent
echo.
echo Estimated Savings:
echo - Time: 95%+ reduction
echo - Cost: 90%+ reduction
echo - Consistency: Significant improvement

ENDLOCAL
pause