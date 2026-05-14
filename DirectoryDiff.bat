@echo off
SETLOCAL EnableDelayedExpansion

SET "START_DIRECTORY_A=D:\Main\Photos"
SET "START_DIRECTORY_B=E:\Main\Photos"
SET "OUTPUT_FILE=%USERPROFILE%\Desktop\Output.txt"

echo.>> "%OUTPUT_FILE%"
echo =====START=====================================================================>> "%OUTPUT_FILE%"
echo %DATE% %TIME%>> "%OUTPUT_FILE%"
echo Directory A: !START_DIRECTORY_A!>> "%OUTPUT_FILE%"
echo Directory B: !START_DIRECTORY_B!>> "%OUTPUT_FILE%"
echo.>> "%OUTPUT_FILE%"

SET /A filesACount=0
SET /A filesBCount=0
SET /A errorCount=0
FOR /R "%START_DIRECTORY_A%" %%f IN (*) DO (
    echo Processing file: "%%f"
    SET "outputCurrentLine=N/A"
    
    IF EXIST "%%f" (
        SET /A filesACount+=1

        SET "equivalentBFilePath=%%f"
        SET "equivalentBFilePath=!equivalentBFilePath:%START_DIRECTORY_A%=%START_DIRECTORY_B%!"
        REM echo !equivalentBFilePath!
        
        IF EXIST "!equivalentBFilePath!" (
            SET /A filesBCount+=1
            
            FOR /F "delims=" %%A IN ('certutil -hashfile "%%f" SHA256 ^| find /v ":"') DO SET "fileAHash=%%A"
            FOR /F "delims=" %%A IN ('certutil -hashfile "!equivalentBFilePath!" SHA256 ^| find /v ":"') DO SET "fileBHash=%%A"
            
            REM echo !fileAHash!
            REM echo !fileBHash!
            
            IF "!fileAHash!" == "!fileBHash!" (
                SET "outputCurrentLine=OK: %%f !fileAHash! !equivalentBFilePath!"
            ) ELSE (
                SET /A errorCount+=1
                echo BAD, #!errorCount!: %%f !fileAHash! !equivalentBFilePath! !fileBHash!
                SET "outputCurrentLine=BAD, #!errorCount!: %%f !fileAHash! !equivalentBFilePath! !fileBHash!"
            )
        ) ELSE (
            SET /A errorCount+=1
            echo BAD, #!errorCount!: File does not exist on B: "!equivalentBFilePath!"
            SET "outputCurrentLine=BAD, #!errorCount!: File does not exist on B: !equivalentBFilePath!"
        )
    ) ELSE (
        SET /A errorCount+=1
        echo BAD, #!errorCount!: File A does not exist: "%%f"
        SET "outputCurrentLine=BAD, #!errorCount!: File A does not exist: %%f"
    )
    
    echo !outputCurrentLine!>> "%OUTPUT_FILE%"
)

echo.>> "%OUTPUT_FILE%"
echo %DATE% %TIME%>> "%OUTPUT_FILE%"
echo A File Count: !filesACount!
echo A File Count: !filesACount!>> "%OUTPUT_FILE%"
echo B File Count: !filesBCount!
echo B File Count: !filesBCount!>> "%OUTPUT_FILE%"
echo Errors: !errorCount!
echo Errors: !errorCount!>> "%OUTPUT_FILE%"
echo =====END=======================================================================>> "%OUTPUT_FILE%"

PAUSE
