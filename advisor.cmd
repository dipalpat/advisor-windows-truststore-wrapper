@echo off
setlocal
rem Wrapper for the advisor CLI: adds -Djavax.net.ssl.* from the JDK truststore.
rem Truststore order: %JAVA_HOME%\lib\security\jssecacerts, then ...\cacerts, else none.
rem The truststore password is NOT passed unless ADVISOR_TRUSTSTORE_PASSWORD is set.

rem ---- 1. Find the real advisor CLI
set "REAL=%ADVISOR_REAL%"
if not defined REAL if exist "%~dp0advisor-real.exe" set "REAL=%~dp0advisor-real.exe"
if not defined REAL for /f "delims=" %%A in ('where advisor.exe 2^>nul') do if not defined REAL set "REAL=%%A"
if not defined REAL goto :noadvisor
if not exist "%REAL%" goto :noadvisor

rem ---- 2. Find Java (JAVA_HOME, else the java on PATH)
set "JH=%JAVA_HOME%"
if not defined JH for /f "delims=" %%J in ('where java.exe 2^>nul') do if not defined JH set "JH=%%~dpJ.."
if not defined JH goto :nojava

rem ---- 3. Pick the truststore
set "TS="
if exist "%JH%\lib\security\jssecacerts" set "TS=%JH%\lib\security\jssecacerts"
if not defined TS if exist "%JH%\lib\security\cacerts" set "TS=%JH%\lib\security\cacerts"
if not defined TS goto :nostore

if defined ADVISOR_WRAPPER_DEBUG >&2 echo advisor wrapper: using truststore %TS%
if defined ADVISOR_TRUSTSTORE_PASSWORD goto :withpw
"%REAL%" "-Djavax.net.ssl.trustStore=%TS%" %*
exit /b %ERRORLEVEL%

:withpw
"%REAL%" "-Djavax.net.ssl.trustStore=%TS%" "-Djavax.net.ssl.trustStorePassword=%ADVISOR_TRUSTSTORE_PASSWORD%" %*
exit /b %ERRORLEVEL%

:noadvisor
>&2 echo advisor wrapper: cannot find the real advisor CLI. Rename advisor.exe to advisor-real.exe in the same folder as this file, or set ADVISOR_REAL to the full path of advisor.exe.
exit /b 1

:nojava
>&2 echo advisor wrapper: JAVA_HOME is not set and java was not found on PATH. Please set JAVA_HOME to your JDK folder. Running advisor without a custom truststore.
goto :plain

:nostore
>&2 echo advisor wrapper: no jssecacerts or cacerts found under %JH%\lib\security - please check JAVA_HOME. Running advisor without a custom truststore.

:plain
"%REAL%" %*
exit /b %ERRORLEVEL%
