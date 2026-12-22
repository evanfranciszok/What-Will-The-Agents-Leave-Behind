# Xnose

```bash
docker build -t xnose /xnose_c#
```

run
```bash
docker run --rm     -v /home/evanf/testRepo/c#/jellyfin:/repo     xnose /repo/Jellyfin.slnx
```
Then in the folder of the volume the output results will be placed in json format

# TSDetector

```bash
java -jar TestSmellDetector.jar -p path/to/project -o results.csv
```

java -jar TestSmellDetector.jar -p /home/evanf/testRepo/java/SmartTube -o results.csv

input should be a csv file format. This is the problem.

Input

Prior to executing the tool, an CSV file needs to be created. The CSV file specifies the list of test files (and their associated production file). This file will be used as input to the tool. The format of the file should be:

                    appName,pathToTestFile,pathToProductionFile
                

Example:

                    myCoolApp,F:\Apps\myCoolApp\code\test\GraphTest.java,F:\Apps\myCoolApp\code\src\Graph.java
                    myCoolApp,F:\Apps\myCoolApp\code\test\EmployeeTest.java,F:\Apps\myCoolApp\code\src\Employee.java
                    myCoolApp,F:\Apps\myCoolApp\code\test\EmployeeRelationship.java
                

Note: In the event a production file is not associated with a test file, then detection for test smells that require production files are not run.
