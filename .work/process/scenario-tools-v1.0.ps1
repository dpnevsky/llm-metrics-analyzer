# Test-only tool v1.1. Run from the project root on Windows PowerShell 5.1 or 7.
param(
    [ValidateSet('Prepare','Run')][string]$Mode = 'Prepare',
    [ValidateSet('primary','final')][string]$Phase = 'primary',
    [string]$RunId,
    [string]$VersionId,
    [string]$Jar = 'target/llm-metrics-analyzer-1.0-SNAPSHOT.jar',
    [string[]]$CaseIds = @()
)
$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
if (-not (Test-Path -LiteralPath 'pom.xml' -PathType Leaf)) { throw 'Run from the project root.' }
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) { throw 'This tool is for Windows.' }
$utf8 = New-Object System.Text.UTF8Encoding($false)
$nl = [Environment]::NewLine
$expectedRoot = Join-Path $root '.work/process/expected-v1.0'
# Fixed inputs and independently calculated expected values; no application calls in Prepare.
$spec = @'
{
  "keys": [
    "total_requests",
    "successful_requests",
    "failed_requests",
    "error_rate_percent",
    "avg_latency_ms",
    "min_latency_ms",
    "max_latency_ms",
    "p50_latency_ms",
    "p95_latency_ms",
    "p99_latency_ms",
    "total_input_tokens",
    "total_output_tokens",
    "total_tokens"
  ],
  "profiles": {
    "E01": ["5","3","2","40.00","400.00","100","1000","300","1000","1000","150","100","250"],
    "E02": ["0","0","0","N/A","N/A","N/A","N/A","N/A","N/A","N/A","0","0","0"],
    "E03": ["1","1","0","0.00","123.00","123","123","123","123","123","7","11","18"],
    "E04": ["1","0","1","100.00","0.00","0","0","0","0","0","0","0","0"],
    "E05": ["2","1","1","50.00","2147483647.00","2147483647","2147483647","2147483647","2147483647","2147483647","4294967294","4294967294","8589934588"],
    "E06": ["20","20","0","0.00","10.50","1","20","10","19","20","20","40","60"],
    "E07": ["32","31","1","3.13","0.13","0","1","0","1","1","0","0","0"],
    "E08": ["3","2","1","33.33","13.33","10","20","10","20","20","5","8","13"],
    "E08B": ["2","1","1","50.00","15.00","10","20","10","20","20","4","6","10"]
  },
  "fixtures": [
    {"path":"src/test/resources/data/sample.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,20\nmodel-a,SUCCESS,200,20,30\nmodel-b,ERROR,300,30,0\nmodel-b,SUCCESS,400,40,50\nmodel-a,ERROR,1000,50,0\n"},
    {"path":"src/test/resources/data/header-only.csv","text":"model,status,latency_ms,input_tokens,output_tokens\n"},
    {"path":"src/test/resources/data/single-success.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,123,7,11\n"},
    {"path":"src/test/resources/data/single-error-zero.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,ERROR,0,0,0\n"},
    {"path":"src/test/resources/data/max-values.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,2147483647,2147483647,2147483647\nmodel-b,ERROR,2147483647,2147483647,2147483647\n"},
    {"path":"src/test/resources/data/percentiles.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,20,1,2\nmodel-a,SUCCESS,19,1,2\nmodel-a,SUCCESS,18,1,2\nmodel-a,SUCCESS,17,1,2\nmodel-a,SUCCESS,16,1,2\nmodel-a,SUCCESS,15,1,2\nmodel-a,SUCCESS,14,1,2\nmodel-a,SUCCESS,13,1,2\nmodel-a,SUCCESS,12,1,2\nmodel-a,SUCCESS,11,1,2\nmodel-a,SUCCESS,10,1,2\nmodel-a,SUCCESS,9,1,2\nmodel-a,SUCCESS,8,1,2\nmodel-a,SUCCESS,7,1,2\nmodel-a,SUCCESS,6,1,2\nmodel-a,SUCCESS,5,1,2\nmodel-a,SUCCESS,4,1,2\nmodel-a,SUCCESS,3,1,2\nmodel-a,SUCCESS,2,1,2\nmodel-a,SUCCESS,1,1,2\n"},
    {"path":"src/test/resources/data/rounding.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,ERROR,1,0,0\nmodel-a,SUCCESS,1,0,0\nmodel-a,SUCCESS,1,0,0\nmodel-a,SUCCESS,1,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\nmodel-a,SUCCESS,0,0,0\n"},
    {"path":"src/test/resources/data/duplicates.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,010,001,002\nmodel-a,SUCCESS,010,001,002\nmodel-a,ERROR,020,003,004\n"},
    {"path":"src/test/resources/data/valid-model-zeroes.csv","text":"model,status,latency_ms,input_tokens,output_tokens\naZ09._:/-,SUCCESS,00000000000000000010,00000000000000000001,00000000000000000002\n0,ERROR,20,3,4\n"},
    {"path":"src/test/resources/data/invalid-header-01.csv","text":""},
    {"path":"src/test/resources/data/invalid-header-02.csv","text":"model-a,SUCCESS,100,10,20\n"},
    {"path":"src/test/resources/data/invalid-header-03.csv","text":"status,model,latency_ms,input_tokens,output_tokens\n"},
    {"path":"src/test/resources/data/invalid-header-04.csv","text":"Model,status,latency_ms,input_tokens,output_tokens\n"},
    {"path":"src/test/resources/data/invalid-header-05.csv","text":"model,status,latency_ms,input_tokens,output_tokens,extra\n"},
    {"path":"src/test/resources/data/invalid-header-06.csv","text":"model,status,latency_ms,input_tokens\n"},
    {"path":"src/test/resources/data/invalid-header-07.csv","text":"\ufeffmodel,status,latency_ms,input_tokens,output_tokens\n"},
    {"path":"src/test/resources/data/invalid-header-08.csv","text":"model,status,latency_ms,input_tokens,output_tokens \n"},
    {"path":"src/test/resources/data/invalid-header-09.csv","text":"\"model\",status,latency_ms,input_tokens,output_tokens\n"},
    {"path":"src/test/resources/data/invalid-record-01.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,20\nmodel-b,SUCCESS,200,30\n"},
    {"path":"src/test/resources/data/invalid-record-02.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,20\nmodel-b,SUCCESS,200,30\nmodel-c,UNKNOWN,0,0,0\n"},
    {"path":"src/test/resources/data/invalid-field-01.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,UNKNOWN,100,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-02.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,success,100,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-03.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,-1,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-04.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,1.5,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-05.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,-10,20\n"},
    {"path":"src/test/resources/data/invalid-field-06.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,-20\n"},
    {"path":"src/test/resources/data/invalid-field-07.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,2147483648,20\n"},
    {"path":"src/test/resources/data/invalid-field-08.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,,20\n"},
    {"path":"src/test/resources/data/invalid-field-09.csv","text":"model,status,latency_ms,input_tokens,output_tokens\n,SUCCESS,100,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-10.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel a,SUCCESS,100,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-11.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS, 100,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-12.csv","text":"model,status,latency_ms,input_tokens,output_tokens\n\"model-a\",SUCCESS,100,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-13.csv","text":"model,status,latency_ms,input_tokens,output_tokens\n\n"},
    {"path":"src/test/resources/data/invalid-field-14.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,20,30\n"},
    {"path":"src/test/resources/data/invalid-field-15.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,+100,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-16.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,1e3,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-17.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,2147483648,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-18.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,2147483648\n"},
    {"path":"src/test/resources/data/invalid-field-19.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,\n"},
    {"path":"src/test/resources/data/invalid-field-20.csv","text":"model,status,latency_ms,input_tokens,output_tokens\n-model,SUCCESS,100,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-21.csv","text":"model,status,latency_ms,input_tokens,output_tokens\n\u043c\u043e\u0434\u0435\u043b\u044c,SUCCESS,100,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-22.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,,100,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-23.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,\u0661\u0660\u0660,10,20\n"},
    {"path":"src/test/resources/data/invalid-field-24.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,20 \n"},
    {"path":"src/test/resources/data/invalid-field-25.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,\"100\",10,20\n"},
    {"path":"src/test/resources/data/invalid-field-26.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,,10,20\n"},
    {"path":"src/test/resources/data/locked.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,20\n"},
    {"path":"src/test/resources/data/sample-crlf.csv","text":"model,status,latency_ms,input_tokens,output_tokens\r\nmodel-a,SUCCESS,100,10,20\r\nmodel-a,SUCCESS,200,20,30\r\nmodel-b,ERROR,300,30,0\r\nmodel-b,SUCCESS,400,40,50\r\nmodel-a,ERROR,1000,50,0\r\n"},
    {"path":"src/test/resources/data/sample-cr.csv","text":"model,status,latency_ms,input_tokens,output_tokens\rmodel-a,SUCCESS,100,10,20\rmodel-a,SUCCESS,200,20,30\rmodel-b,ERROR,300,30,0\rmodel-b,SUCCESS,400,40,50\rmodel-a,ERROR,1000,50,0\r"},
    {"path":"src/test/resources/data/sample-no-final-newline.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,20\nmodel-a,SUCCESS,200,20,30\nmodel-b,ERROR,300,30,0\nmodel-b,SUCCESS,400,40,50\nmodel-a,ERROR,1000,50,0"},
    {"path":"src/test/resources/data/sample with spaces.csv","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,20\nmodel-a,SUCCESS,200,20,30\nmodel-b,ERROR,300,30,0\nmodel-b,SUCCESS,400,40,50\nmodel-a,ERROR,1000,50,0\n"},
    {"path":"src/test/resources/data/sample-no-extension","text":"model,status,latency_ms,input_tokens,output_tokens\nmodel-a,SUCCESS,100,10,20\nmodel-a,SUCCESS,200,20,30\nmodel-b,ERROR,300,30,0\nmodel-b,SUCCESS,400,40,50\nmodel-a,ERROR,1000,50,0\n"},
    {"path":"src/test/resources/data/invalid-utf8.csv","base64":"bW9kZWwsc3RhdHVzLGxhdGVuY3lfbXMsaW5wdXRfdG9rZW5zLG91dHB1dF90b2tlbnMKwygsU1VDQ0VTUywxMDAsMTAsMjAK"},
    {"path":"src/test/java/ArgumentProbe.java","text":"public class ArgumentProbe {\n    public static void main(String[] args) {\n        System.out.print(args.length);\n        for (String arg : args) System.out.print(\":\" + arg.length());\n        System.out.println();\n    }\n}\n"}
  ],
  "cases": [
    {"id":"S01","name":"\u0421\u043c\u0435\u0448\u0430\u043d\u043d\u0430\u044f \u0432\u044b\u0431\u043e\u0440\u043a\u0430","args":["src/test/resources/data/sample.csv"],"profile":"E01","error":"","code":0},
    {"id":"S02","name":"\u0422\u043e\u043b\u044c\u043a\u043e \u0437\u0430\u0433\u043e\u043b\u043e\u0432\u043e\u043a","args":["src/test/resources/data/header-only.csv"],"profile":"E02","error":"","code":0},
    {"id":"S03","name":"\u041e\u0434\u0438\u043d \u0443\u0441\u043f\u0435\u0448\u043d\u044b\u0439 \u0437\u0430\u043f\u0440\u043e\u0441","args":["src/test/resources/data/single-success.csv"],"profile":"E03","error":"","code":0},
    {"id":"S04","name":"\u041e\u0434\u0438\u043d \u043d\u0435\u0443\u0441\u043f\u0435\u0448\u043d\u044b\u0439 \u0437\u0430\u043f\u0440\u043e\u0441 \u0441 \u043d\u0443\u043b\u044f\u043c\u0438","args":["src/test/resources/data/single-error-zero.csv"],"profile":"E04","error":"","code":0},
    {"id":"S05","name":"\u041c\u0430\u043a\u0441\u0438\u043c\u0443\u043c\u044b \u0438 \u043f\u0435\u0440\u0435\u043f\u043e\u043b\u043d\u0435\u043d\u0438\u0435 int","args":["src/test/resources/data/max-values.csv"],"profile":"E05","error":"","code":0},
    {"id":"S06","name":"Nearest Rank, \u043d\u0435\u0441\u043e\u0440\u0442\u0438\u0440\u043e\u0432\u0430\u043d\u043d\u044b\u0435 \u0434\u0430\u043d\u043d\u044b\u0435","args":["src/test/resources/data/percentiles.csv"],"profile":"E06","error":"","code":0},
    {"id":"S07","name":"\u0413\u0440\u0430\u043d\u0438\u0446\u0430 \u043e\u043a\u0440\u0443\u0433\u043b\u0435\u043d\u0438\u044f HALF_UP","args":["src/test/resources/data/rounding.csv"],"profile":"E07","error":"","code":0},
    {"id":"S08.1","name":"\u0414\u0443\u0431\u043b\u0438 \u0438 \u0432\u0435\u0434\u0443\u0449\u0438\u0435 \u043d\u0443\u043b\u0438","args":["src/test/resources/data/duplicates.csv"],"profile":"E08","error":"","code":0},
    {"id":"S08.2","name":"\u0414\u043e\u043f\u0443\u0441\u0442\u0438\u043c\u044b\u0435 \u0441\u0438\u043c\u0432\u043e\u043b\u044b model, \u0434\u043b\u0438\u043d\u043d\u044b\u0435 \u0432\u0435\u0434\u0443\u0449\u0438\u0435 \u043d\u0443\u043b\u0438","args":["src/test/resources/data/valid-model-zeroes.csv"],"profile":"E08B","error":"","code":0},
    {"id":"S09.1","name":"\u041f\u0443\u0441\u0442\u043e\u0439 \u0444\u0430\u0439\u043b","args":["src/test/resources/data/invalid-header-01.csv"],"profile":"","error":"ERROR: invalid CSV header","code":1},
    {"id":"S09.2","name":"\u041d\u0435\u0442 \u0437\u0430\u0433\u043e\u043b\u043e\u0432\u043a\u0430","args":["src/test/resources/data/invalid-header-02.csv"],"profile":"","error":"ERROR: invalid CSV header","code":1},
    {"id":"S09.3","name":"\u041f\u043e\u0440\u044f\u0434\u043e\u043a \u0441\u0442\u043e\u043b\u0431\u0446\u043e\u0432 \u0438\u0437\u043c\u0435\u043d\u0451\u043d","args":["src/test/resources/data/invalid-header-03.csv"],"profile":"","error":"ERROR: invalid CSV header","code":1},
    {"id":"S09.4","name":"\u0418\u0437\u043c\u0435\u043d\u0451\u043d \u0440\u0435\u0433\u0438\u0441\u0442\u0440","args":["src/test/resources/data/invalid-header-04.csv"],"profile":"","error":"ERROR: invalid CSV header","code":1},
    {"id":"S09.5","name":"\u041b\u0438\u0448\u043d\u0438\u0439 \u0441\u0442\u043e\u043b\u0431\u0435\u0446","args":["src/test/resources/data/invalid-header-05.csv"],"profile":"","error":"ERROR: invalid CSV header","code":1},
    {"id":"S09.6","name":"\u041d\u0435\u0434\u043e\u0441\u0442\u0430\u044e\u0449\u0438\u0439 \u0441\u0442\u043e\u043b\u0431\u0435\u0446","args":["src/test/resources/data/invalid-header-06.csv"],"profile":"","error":"ERROR: invalid CSV header","code":1},
    {"id":"S09.7","name":"UTF-8 BOM","args":["src/test/resources/data/invalid-header-07.csv"],"profile":"","error":"ERROR: invalid CSV header","code":1},
    {"id":"S09.8","name":"\u041f\u0440\u043e\u0431\u0435\u043b \u0432 \u0437\u0430\u0433\u043e\u043b\u043e\u0432\u043a\u0435","args":["src/test/resources/data/invalid-header-08.csv"],"profile":"","error":"ERROR: invalid CSV header","code":1},
    {"id":"S09.9","name":"\u041a\u0430\u0432\u044b\u0447\u043a\u0438 \u0432 \u0437\u0430\u0433\u043e\u043b\u043e\u0432\u043a\u0435","args":["src/test/resources/data/invalid-header-09.csv"],"profile":"","error":"ERROR: invalid CSV header","code":1},
    {"id":"S10.1","name":"\u041d\u0435\u043a\u043e\u0440\u0440\u0435\u043a\u0442\u043d\u0430\u044f \u0437\u0430\u043f\u0438\u0441\u044c \u043f\u043e\u0441\u043b\u0435 \u043a\u043e\u0440\u0440\u0435\u043a\u0442\u043d\u043e\u0439","args":["src/test/resources/data/invalid-record-01.csv"],"profile":"","error":"ERROR: invalid CSV record at line 3","code":1},
    {"id":"S10.2","name":"\u041d\u0435\u043a\u043e\u0440\u0440\u0435\u043a\u0442\u043d\u0430\u044f \u0437\u0430\u043f\u0438\u0441\u044c \u043f\u043e\u0441\u043b\u0435 \u043a\u043e\u0440\u0440\u0435\u043a\u0442\u043d\u043e\u0439 \u0438 \u0435\u0449\u0451 \u043e\u0434\u043d\u0430 \u043e\u0448\u0438\u0431\u043a\u0430","args":["src/test/resources/data/invalid-record-02.csv"],"profile":"","error":"ERROR: invalid CSV record at line 3","code":1},
    {"id":"S11.1","name":"\u041d\u0435\u0438\u0437\u0432\u0435\u0441\u0442\u043d\u044b\u0439 \u0441\u0442\u0430\u0442\u0443\u0441","args":["src/test/resources/data/invalid-field-01.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.2","name":"\u041d\u0438\u0436\u043d\u0438\u0439 \u0440\u0435\u0433\u0438\u0441\u0442\u0440 \u0441\u0442\u0430\u0442\u0443\u0441\u0430","args":["src/test/resources/data/invalid-field-02.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.3","name":"latency \u043d\u0438\u0436\u0435 \u043d\u0443\u043b\u044f","args":["src/test/resources/data/invalid-field-03.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.4","name":"\u0414\u0440\u043e\u0431\u044c","args":["src/test/resources/data/invalid-field-04.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.5","name":"input_tokens \u043d\u0438\u0436\u0435 \u043d\u0443\u043b\u044f","args":["src/test/resources/data/invalid-field-05.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.6","name":"output_tokens \u043d\u0438\u0436\u0435 \u043d\u0443\u043b\u044f","args":["src/test/resources/data/invalid-field-06.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.7","name":"input_tokens \u0432\u044b\u0448\u0435 max","args":["src/test/resources/data/invalid-field-07.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.8","name":"\u041f\u0443\u0441\u0442\u043e\u0439 input_tokens","args":["src/test/resources/data/invalid-field-08.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.9","name":"\u041f\u0443\u0441\u0442\u0430\u044f \u043c\u043e\u0434\u0435\u043b\u044c","args":["src/test/resources/data/invalid-field-09.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.10","name":"\u041f\u0440\u043e\u0431\u0435\u043b \u0432\u043d\u0443\u0442\u0440\u0438 model","args":["src/test/resources/data/invalid-field-10.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.11","name":"\u041f\u0440\u043e\u0431\u0435\u043b \u043f\u0435\u0440\u0435\u0434 \u0447\u0438\u0441\u043b\u043e\u043c","args":["src/test/resources/data/invalid-field-11.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.12","name":"\u041a\u0430\u0432\u044b\u0447\u043a\u0438 model","args":["src/test/resources/data/invalid-field-12.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.13","name":"\u041f\u0443\u0441\u0442\u0430\u044f \u0441\u0442\u0440\u043e\u043a\u0430","args":["src/test/resources/data/invalid-field-13.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.14","name":"\u041b\u0438\u0448\u043d\u0435\u0435 \u043f\u043e\u043b\u0435","args":["src/test/resources/data/invalid-field-14.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.15","name":"\u0417\u043d\u0430\u043a \u043f\u043b\u044e\u0441","args":["src/test/resources/data/invalid-field-15.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.16","name":"\u042d\u043a\u0441\u043f\u043e\u043d\u0435\u043d\u0446\u0438\u0430\u043b\u044c\u043d\u0430\u044f \u0437\u0430\u043f\u0438\u0441\u044c","args":["src/test/resources/data/invalid-field-16.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.17","name":"latency \u0432\u044b\u0448\u0435 max","args":["src/test/resources/data/invalid-field-17.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.18","name":"output_tokens \u0432\u044b\u0448\u0435 max","args":["src/test/resources/data/invalid-field-18.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.19","name":"\u041f\u0443\u0441\u0442\u043e\u0439 output_tokens \u0432 \u043a\u043e\u043d\u0446\u0435","args":["src/test/resources/data/invalid-field-19.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.20","name":"\u041d\u0435\u0434\u043e\u043f\u0443\u0441\u0442\u0438\u043c\u044b\u0439 \u043f\u0435\u0440\u0432\u044b\u0439 \u0441\u0438\u043c\u0432\u043e\u043b model","args":["src/test/resources/data/invalid-field-20.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.21","name":"Unicode model","args":["src/test/resources/data/invalid-field-21.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.22","name":"\u041f\u0443\u0441\u0442\u043e\u0439 \u0441\u0442\u0430\u0442\u0443\u0441","args":["src/test/resources/data/invalid-field-22.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.23","name":"\u041d\u0435 ASCII-\u0446\u0438\u0444\u0440\u044b","args":["src/test/resources/data/invalid-field-23.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.24","name":"\u041f\u0440\u043e\u0431\u0435\u043b \u043f\u043e\u0441\u043b\u0435 \u0447\u0438\u0441\u043b\u0430","args":["src/test/resources/data/invalid-field-24.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.25","name":"\u041a\u0430\u0432\u044b\u0447\u043a\u0438 \u0432\u043e\u043a\u0440\u0443\u0433 \u0447\u0438\u0441\u043b\u0430","args":["src/test/resources/data/invalid-field-25.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S11.26","name":"\u041f\u0443\u0441\u0442\u043e\u0439 latency_ms","args":["src/test/resources/data/invalid-field-26.csv"],"profile":"","error":"ERROR: invalid CSV record at line 2","code":1},
    {"id":"S12.1","name":"\u041e\u0442\u0441\u0443\u0442\u0441\u0442\u0432\u0443\u044e\u0449\u0438\u0439 \u0444\u0430\u0439\u043b","args":["src/test/resources/data/absent-q01.csv"],"profile":"","error":"ERROR: cannot read input file","code":1,"mode":"absent"},
    {"id":"S12.2","name":"\u0414\u0438\u0440\u0435\u043a\u0442\u043e\u0440\u0438\u044f \u0432\u043c\u0435\u0441\u0442\u043e \u0444\u0430\u0439\u043b\u0430","args":["src/test/resources/data"],"profile":"","error":"ERROR: cannot read input file","code":1},
    {"id":"S12.3","name":"\u0424\u0430\u0439\u043b \u043d\u0435\u0434\u043e\u0441\u0442\u0443\u043f\u0435\u043d \u0434\u043b\u044f \u0447\u0442\u0435\u043d\u0438\u044f \u0438\u0437-\u0437\u0430 \u044d\u043a\u0441\u043a\u043b\u044e\u0437\u0438\u0432\u043d\u043e\u0439 \u0431\u043b\u043e\u043a\u0438\u0440\u043e\u0432\u043a\u0438","args":["src/test/resources/data/locked.csv"],"profile":"","error":"ERROR: cannot read input file","code":1,"mode":"locked"},
    {"id":"S12.4","name":"\u041d\u0435\u0434\u043e\u043f\u0443\u0441\u0442\u0438\u043c\u044b\u0439 \u043f\u0443\u0442\u044c Windows","args":["bad|file.csv"],"profile":"","error":"ERROR: cannot read input file","code":1},
    {"id":"S13.1","name":"\u041d\u0435\u0442 \u0430\u0440\u0433\u0443\u043c\u0435\u043d\u0442\u043e\u0432","args":[],"profile":"","error":"ERROR: expected exactly one input file","code":2,"probe":"0"},
    {"id":"S13.2","name":"\u0414\u0432\u0430 \u0430\u0440\u0433\u0443\u043c\u0435\u043d\u0442\u0430","args":["src/test/resources/data/sample.csv","src/test/resources/data/sample.csv"],"profile":"","error":"ERROR: expected exactly one input file","code":2,"probe":"2:34:34"},
    {"id":"S13.3","name":"\u0415\u0434\u0438\u043d\u0441\u0442\u0432\u0435\u043d\u043d\u044b\u0439 \u043f\u0443\u0441\u0442\u043e\u0439 \u0430\u0440\u0433\u0443\u043c\u0435\u043d\u0442","args":[""],"profile":"","error":"ERROR: expected exactly one input file","code":2,"probe":"1:0"},
    {"id":"S13.4","name":"\u0415\u0434\u0438\u043d\u0441\u0442\u0432\u0435\u043d\u043d\u044b\u0439 \u0430\u0440\u0433\u0443\u043c\u0435\u043d\u0442 \u0438\u0437 \u043e\u0434\u043d\u043e\u0433\u043e \u043f\u0440\u043e\u0431\u0435\u043b\u0430","args":[" "],"profile":"","error":"ERROR: cannot read input file","code":1,"probe":"1:1"},
    {"id":"S14.1","name":"LF","args":["src/test/resources/data/sample.csv"],"profile":"E01","error":"","code":0},
    {"id":"S14.2","name":"CRLF","args":["src/test/resources/data/sample-crlf.csv"],"profile":"E01","error":"","code":0},
    {"id":"S14.3","name":"CR","args":["src/test/resources/data/sample-cr.csv"],"profile":"E01","error":"","code":0},
    {"id":"S14.4","name":"\u041d\u0435\u0442 \u0437\u0430\u0432\u0435\u0440\u0448\u0430\u044e\u0449\u0435\u0433\u043e \u043f\u0435\u0440\u0435\u0432\u043e\u0434\u0430 \u0441\u0442\u0440\u043e\u043a\u0438","args":["src/test/resources/data/sample-no-final-newline.csv"],"profile":"E01","error":"","code":0},
    {"id":"S14.5","name":"\u0410\u0431\u0441\u043e\u043b\u044e\u0442\u043d\u044b\u0439 \u043f\u0443\u0442\u044c","args":["src/test/resources/data/sample.csv"],"profile":"E01","error":"","code":0,"mode":"absolute"},
    {"id":"S14.6","name":"\u041e\u0442\u043d\u043e\u0441\u0438\u0442\u0435\u043b\u044c\u043d\u044b\u0439 \u043f\u0443\u0442\u044c","args":["src/test/resources/data/sample.csv"],"profile":"E01","error":"","code":0},
    {"id":"S14.7","name":"\u041f\u0443\u0442\u044c \u0441 \u043f\u0440\u043e\u0431\u0435\u043b\u0430\u043c\u0438","args":["src/test/resources/data/sample with spaces.csv"],"profile":"E01","error":"","code":0},
    {"id":"S14.8","name":"\u041b\u043e\u043a\u0430\u043b\u044c ru_RU","args":["src/test/resources/data/sample.csv"],"profile":"E01","error":"","code":0,"jvm":["-Duser.language=ru","-Duser.country=RU"]},
    {"id":"S14.9","name":"\u0424\u0430\u0439\u043b \u0431\u0435\u0437 \u0440\u0430\u0441\u0448\u0438\u0440\u0435\u043d\u0438\u044f","args":["src/test/resources/data/sample-no-extension"],"profile":"E01","error":"","code":0},
    {"id":"S15","name":"\u041d\u0435\u043a\u043e\u0440\u0440\u0435\u043a\u0442\u043d\u0430\u044f UTF-8 \u043f\u043e\u0441\u043b\u0435\u0434\u043e\u0432\u0430\u0442\u0435\u043b\u044c\u043d\u043e\u0441\u0442\u044c","args":["src/test/resources/data/invalid-utf8.csv"],"profile":"","error":"ERROR: cannot read input file","code":1}
  ],
  "probe": "src/test/java/ArgumentProbe.java"
}
'@ | ConvertFrom-Json

function Get-ExpectedText($c) {
    $stdout = ''
    $stderr = ''
    if ($c.profile) {
        $values = $spec.profiles.PSObject.Properties[$c.profile].Value
        $lines = for ($i=0; $i -lt $spec.keys.Count; $i++) {
            '{0}={1}' -f $spec.keys[$i], $values[$i]
        }
        $stdout = ($lines -join $nl) + $nl
    } else { $stderr = $c.error + $nl }
    return @{ stdout=$stdout; stderr=$stderr; exit=([string]$c.code + $nl) }
}
function Save-Or-Check([string]$path, [byte[]]$bytes, [bool]$create) {
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($path)) -cne [Convert]::ToBase64String($bytes)) {
            throw "Existing file differs from agreed Q01 content: $path"
        }
    } elseif ($create) {
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
        [IO.File]::WriteAllBytes($path,$bytes)
    } else { throw "Missing input or expected file: $path" }
}
function Save-Text([string]$path,[string]$text) {
    [IO.File]::WriteAllText($path,$text,$utf8)
}
foreach ($f in $spec.fixtures) {
    if ($null -ne $f.PSObject.Properties['base64']) { $bytes = [Convert]::FromBase64String($f.base64) } else { $bytes = $utf8.GetBytes([string]$f.text) }
    Save-Or-Check (Join-Path $root $f.path) $bytes ($Mode -eq 'Prepare')
}
foreach ($c in $spec.cases) {
    $e = Get-ExpectedText $c
    $dir = Join-Path $expectedRoot $c.id
    foreach ($k in @('stdout','stderr','exit')) {
        Save-Or-Check (Join-Path $dir "$k.txt") ($utf8.GetBytes([string]$e[$k])) ($Mode -eq 'Prepare')
    }
}
if (Test-Path -LiteralPath (Join-Path $root 'src/test/resources/data/absent-q01.csv')) {
    throw 'S12.1 requires absent-q01.csv not to exist. Do not delete unrelated files.'
}
if ($Mode -eq 'Prepare') {
    Write-Host ('Prepared/checked {0} fixtures (including 1 test-only probe) and expected files for {1} runs; no application tests run.' -f $spec.fixtures.Count,$spec.cases.Count)
    return
}

# Future execution only, after the corresponding control point permits it.
if (-not $RunId -or $RunId -notmatch '^[A-Za-z0-9_-]+$') { throw 'Provide a unique -RunId.' }
if (-not $VersionId) { throw 'Provide -VersionId (actual commit or saved snapshot identifier).' }
if ($Phase -eq 'final' -and $CaseIds.Count -gt 0) { throw 'Final run must include all cases.' }
if (-not $env:JAVA_HOME) { throw 'Set JAVA_HOME to JDK 17 before running tests.' }
$java = Join-Path $env:JAVA_HOME 'bin/java.exe'
$release = Join-Path $env:JAVA_HOME 'release'
if (-not (Test-Path -LiteralPath $java -PathType Leaf) -or
    -not (Test-Path -LiteralPath $release -PathType Leaf)) {
    throw 'JAVA_HOME must point to an installed JDK 17.'
}
if (-not (Test-Path -LiteralPath (Join-Path $env:JAVA_HOME 'bin/javac.exe') -PathType Leaf) -or
    -not ((Get-Content -LiteralPath $release -Raw) -match '(?m)^JAVA_VERSION="17(?:[.+-][^"]*)?"\s*$')) {
    throw 'JAVA_HOME must point to JDK 17.'
}
$java = (Resolve-Path -LiteralPath $java).Path
$jarPath = (Resolve-Path -LiteralPath $Jar).Path
$commit = (& git rev-parse HEAD 2>$null | Out-String).Trim()
$gitStatus = (& git status --porcelain --untracked-files=normal 2>$null | Out-String)
if ($Phase -eq 'final' -and ($commit -ne $VersionId -or $gitStatus.Trim())) {
    throw 'Final run requires the specified actual HEAD and a clean Git worktree.'
}
$selected = @($spec.cases | Where-Object { $CaseIds.Count -eq 0 -or $_.id -in $CaseIds })
if ($selected.Count -eq 0 -or @($CaseIds | Where-Object { $_ -notin $spec.cases.id }).Count -gt 0) { throw 'Unknown case ID.' }
$run = Join-Path $root ".work/verification/$Phase/$RunId/functional"
if (Test-Path -LiteralPath $run) { throw 'Functional run ID already exists. Never overwrite prior runs.' }
[void][IO.Directory]::CreateDirectory($run)
$jarHash = (Get-FileHash -LiteralPath $jarPath -Algorithm SHA256).Hash
Save-Text (Join-Path $run 'run.json') (([ordered]@{
    date=(Get-Date).ToString('o'); requirements='1.0'; scenarios='1.0'; version=$VersionId;
    gitHead=$commit; gitStatus=$gitStatus; jar=$jarPath; jarSha256=$jarHash;
    pomSha256=(Get-FileHash -LiteralPath 'pom.xml' -Algorithm SHA256).Hash; java=$java;
    phase=$Phase; runnerVersion='1.1'; cases=@($selected.id)
}) | ConvertTo-Json -Depth 5)

# All arguments in this fixed test set contain neither embedded double quotes nor
# trailing backslashes. Quoting each argument preserves the zero-length argument.
function Invoke-RawJava([string[]]$argv,[string]$stdout,[string]$stderr) {
    $quoted = foreach ($a in $argv) {
        if ($a.Contains('"') -or $a.EndsWith('\')) { throw 'Unsupported argument for this test launcher.' }
        '"' + $a + '"'
    }
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName=$java; $psi.Arguments=($quoted -join ' '); $psi.WorkingDirectory=$root
    $psi.UseShellExecute=$false; $psi.RedirectStandardOutput=$true; $psi.RedirectStandardError=$true
    $p = New-Object Diagnostics.Process
    $p.StartInfo=$psi
    $o=$null; $e=$null
    try {
        $o=[IO.File]::Create($stdout); $e=[IO.File]::Create($stderr)
        if (-not $p.Start()) { throw 'Process did not start.' }
        $ot=$p.StandardOutput.BaseStream.CopyToAsync($o)
        $et=$p.StandardError.BaseStream.CopyToAsync($e)
        $p.WaitForExit()
        [void]$ot.GetAwaiter().GetResult()
        [void]$et.GetAwaiter().GetResult()
        return [int]$p.ExitCode
    } finally {
        if ($null -ne $o) { $o.Dispose() }; if ($null -ne $e) { $e.Dispose() }; $p.Dispose()
    }
}
function Same-Bytes([string]$a,[string]$b) {
    return ([Convert]::ToBase64String([IO.File]::ReadAllBytes($a)) -ceq [Convert]::ToBase64String([IO.File]::ReadAllBytes($b)))
}
$results = @()
foreach ($c in $selected) {
    $dir = Join-Path $run $c.id; [void][IO.Directory]::CreateDirectory($dir)
    $exp = Join-Path $expectedRoot $c.id
    foreach ($k in @('stdout','stderr','exit')) { Copy-Item -LiteralPath (Join-Path $exp "$k.txt") -Destination (Join-Path $dir "expected-$k.txt") }
    $argv = @(); foreach ($a in $c.args) { $argv += [string]$a }
    if ($c.mode -eq 'absolute') { $argv = @((Join-Path $root $argv[0])) }
    $jvm = @(); foreach ($a in $c.jvm) { if ($null -ne $a) { $jvm += [string]$a } }
    $fullArgs = @($jvm) + @('-jar',$jarPath) + @($argv)
    $r = [ordered]@{ id=$c.id; date=(Get-Date).ToString('o'); requirements='1.0'; scenarios='1.0'; version=$VersionId;
        java=$java; arguments=@($fullArgs); workingDirectory=$root; expectedExit=[int]$c.code;
        expectedStdout='expected-stdout.txt'; expectedStderr='expected-stderr.txt'; actualExit=$null;
        actualStdout=$null; actualStderr=$null; status='BLOCKED'; details=''; jarSha256=$jarHash }
    $lock=$null
    try {
        if ($null -ne $c.PSObject.Properties['probe']) {
            $po=Join-Path $dir 'probe-stdout.txt'; $pe=Join-Path $dir 'probe-stderr.txt'
            $probeArgs = @((Join-Path $root $spec.probe)) + @($argv)
            $pc=Invoke-RawJava $probeArgs $po $pe
            $r['probeArguments']=@($probeArgs); $r['probeExit']=$pc
            if ($pc -ne 0 -or [IO.File]::ReadAllText($po) -cne ($c.probe+$nl) -or (Get-Item -LiteralPath $pe).Length -ne 0) {
                throw 'Argument delivery probe failed; application case not run.'
            }
        }
        if ($c.mode -eq 'locked') {
            $lockedPath=Join-Path $root $argv[0]
            $lock=[IO.File]::Open($lockedPath,[IO.FileMode]::Open,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
            $denied=$false
            try { $h=[IO.File]::OpenRead($lockedPath); $h.Dispose() } catch [IO.IOException] { $denied=$true }
            $r['independentReadDenied']=$denied
            if (-not $denied) { throw 'Exclusive lock did not block independent reading.' }
        }
        $ao=Join-Path $dir 'stdout.txt'; $ae=Join-Path $dir 'stderr.txt'
        $r.actualExit=Invoke-RawJava $fullArgs $ao $ae
        $r.actualStdout='stdout.txt'; $r.actualStderr='stderr.txt'
        $r['stdoutMatches']=Same-Bytes $ao (Join-Path $dir 'expected-stdout.txt')
        $r['stderrMatches']=Same-Bytes $ae (Join-Path $dir 'expected-stderr.txt')
        $r['exitMatches']=($r.actualExit -eq $r.expectedExit)
        if ($r.stdoutMatches -and $r.stderrMatches -and $r.exitMatches) { $r.status='PASS' }
        else { $r.status='FAIL'; $r.details='Observed mismatch; cause not established.' }
    } catch { $r.details=$_.Exception.Message } finally { if ($null -ne $lock) { $lock.Dispose() } }
    Save-Text (Join-Path $dir 'result.json') ($r | ConvertTo-Json -Depth 6)
    $results += [pscustomobject]$r
    Write-Host ("{0}: {1}" -f $r.id,$r.status)
}
$endHash=(Get-FileHash -LiteralPath $jarPath -Algorithm SHA256).Hash
$endCommit=(& git rev-parse HEAD 2>$null | Out-String).Trim()
$endStatus=(& git status --porcelain --untracked-files=normal 2>$null | Out-String)
$summary=[ordered]@{ date=(Get-Date).ToString('o'); cases=$results.Count; pass=@($results | Where-Object status -eq 'PASS').Count;
    fail=@($results | Where-Object status -eq 'FAIL').Count; blocked=@($results | Where-Object status -eq 'BLOCKED').Count;
    jarUnchanged=($endHash -eq $jarHash); endGitHead=$endCommit; endGitStatus=$endStatus;
    finalVersionCheck=($Phase -ne 'final' -or ($endCommit -eq $VersionId -and -not $endStatus.Trim() -and $endHash -eq $jarHash)) }
Save-Text (Join-Path $run 'summary.json') ($summary | ConvertTo-Json -Depth 5)
$summary | ConvertTo-Json -Depth 5
# The functional runner is only part of the full technical/functional verification.
# User must review results; no checkpoint or acceptance is assigned by this tool.
if ($summary.fail -gt 0 -or $summary.blocked -gt 0 -or -not $summary.jarUnchanged -or -not $summary.finalVersionCheck) { exit 1 }
