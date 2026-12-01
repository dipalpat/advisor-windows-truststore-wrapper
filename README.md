# Advisor CLI truststore wrapper for Windows

`advisor.cmd` makes the Spring Application Advisor CLI automatically use your Java truststore, so you no longer have to add `-Djavax.net.ssl.*` options to every `advisor` command.

It looks for a truststore under your JDK in this order and uses the first one it finds:

1. `%JAVA_HOME%\lib\security\jssecacerts`
2. `%JAVA_HOME%\lib\security\cacerts`

If neither file exists, advisor runs normally without any `-Djavax.net.ssl.*` options and the wrapper prints a warning.

## Setup (about 2 minutes)

1. Open **Command Prompt** and run:
   ```
   where advisor
   ```
   Note the folder that contains `advisor.exe`.

2. In that folder, rename `advisor.exe` to `advisor-real.exe`.
   (If the folder is under `C:\Program Files`, open Command Prompt **as Administrator** for this step.)

3. Download `advisor.cmd` into the same folder:
   ```
   curl.exe -L -o advisor.cmd https://raw.githubusercontent.com/dipalpat/advisor-windows-truststore-wrapper/main/advisor.cmd
   ```
   Run it from that folder, or save the file there from the [GitHub page](advisor.cmd) with **Download raw file**.

4. Open a **new** Command Prompt and check it works:
   ```
   set ADVISOR_WRAPPER_DEBUG=1
   advisor --version
   ```
   You should see a line like `advisor wrapper: using truststore C:\...\lib\security\cacerts`, followed by the advisor version. Then turn the message off:
   ```
   set ADVISOR_WRAPPER_DEBUG=
   ```

That's it. Use `advisor` exactly as before.

## Requirements

- A JDK must be installed. The wrapper uses `JAVA_HOME` if it is set, otherwise the `java` found on your `PATH`.
- **Please make sure `JAVA_HOME` points to your JDK folder**, for example `C:\Program Files\Java\jdk-17`. Check it with `echo %JAVA_HOME%`.
- **Truststore password (optional):** by default the wrapper does **not** pass `-Djavax.net.ssl.trustStorePassword`; Java can read the truststore without it. If your setup needs it, set the `ADVISOR_TRUSTSTORE_PASSWORD` environment variable and the wrapper will pass it. For the Java default password:
  ```
  setx ADVISOR_TRUSTSTORE_PASSWORD changeit
  ```
  (open a new terminal afterwards; use your own password if `jssecacerts` has a different one.)

## Troubleshooting

| Symptom | Fix |
|---|---|
| `cannot find the real advisor CLI` | Repeat step 2, or set `ADVISOR_REAL` to the full path of the renamed `advisor-real.exe`. |
| `JAVA_HOME is not set ...` or `no jssecacerts or cacerts found ...` | Set `JAVA_HOME` to your JDK folder, then open a new terminal. |
| No `using truststore` line in step 4 | The wrapper is not being called. Check that `advisor.exe` was renamed and `advisor.cmd` is in the same folder. |
| `.cmd` file blocked or changed by email/browser | Download it with the `curl.exe` command above instead. |

After upgrading the advisor CLI, repeat step 2, because the installer recreates `advisor.exe`.

## How it works

`advisor.cmd` locates the real CLI (`ADVISOR_REAL`, then `advisor-real.exe` next to the wrapper, then `advisor.exe` on `PATH`), picks the truststore, and runs:

```
advisor-real.exe -Djavax.net.ssl.trustStore=<file> <your arguments>
```

If `ADVISOR_TRUSTSTORE_PASSWORD` is set, `-Djavax.net.ssl.trustStorePassword=<value>` is added as well.
