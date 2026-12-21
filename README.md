# Read START-HERE.txt first

For the old Windows init.sh error use Office-Menu.cmd and press **8**. For Ubuntu Kubernetes use **bash Office-Menu.sh** and choose **9**. Windows and Kubernetes have separate databases.

# Collage Office Records

**Start here** · [Z2 installation and recovery](OFFICE-DEPLOYMENT.md) · [Staff exercises](TRAINING.md) · Sign in and choose **Help & Guide** for searchable instructions.

For Windows testing use the Compose instructions below. For the Ubuntu office server use the separate K3s installation. Do not run both installations on one workstation.

A locally hosted Django and PostgreSQL application for college admissions, faculty assignments, exam results, fee receipts and certificates. The current release candidate is **1.0 RC6**.

| Goal | Start here |
|---|---|
| Install on Windows or Ubuntu | [First run](#first-run-on-your-own-computer) |
| Update RC2 through RC5 | [Upgrade](#upgrade-from-rc2-through-rc5) |
| Delete or recover old records | [Administrator guide](ADMIN-DELETE.md) |
| Configure the office workstation and recovery | [Operations](OPERATIONS.md) |
| Review verification and known limitations | [Tests](TESTS.md) |
| Deploy K3s on a dedicated Ubuntu Z2 | [Kubernetes plan](College_Office_Kubernetes_Plan.md) |

Keep the repository private. Use only fictional test records here. Store real imports, exports, backups, certificates, local configuration and credentials outside the checkout. The three tracked CSV fixtures are synthetic. Never overwrite them with student records.

## Upgrade from RC2 through RC5

1. Leave Docker and the existing containers running. Stop staff data entry during the update. Confirm access to your encrypted backup and the matching office.env. Keep the old release folder.
2. Extract this ZIP into a new folder. Double-click Update-Windows.cmd on the same Windows account and Docker engine. On Ubuntu run bash Update-Linux.sh. The update backs up the running database and rebuilds the application. Stop if the backup fails.
3. Migrations run automatically, including the new office controls table. Preserve the old Docker project name, volume and CollegeOfficeV1 state folder. Do not delete containers or volumes manually. Rollback requires the pre-upgrade database backup together with the corresponding release, because the audit protection is intentionally irreversible through Django migrations.
4. Open http://127.0.0.1:8790/ on the local Windows installation and press Ctrl+F5. Verify your course list and earlier History. Linux office-mode users should use their existing HTTPS address.

## Registration

Choose New application. Select a course and batch. The server uses today's date in India and enforces the inclusive admission window, independent of the teaching dates. Closed batches show a warning. New student IDs are generated at save. Returning students should use Register for another course on their existing record. Save application leaves it pending. Save & enroll makes it active. Save & add another keeps the selected course.

## Faculty and history

As Admin select Faculty → Reset password for an active faculty account. Enter the new password twice, your own admin password and a reason. Send the password privately. The next request on an old session requires login. Existing sign-in lockouts may still need time to expire.

### Remove an old faculty member

1. Go to Faculty → Remove faculty. Check the username, course list and individual assignments.
2. Choose a reason, enter the administrator password, tick the confirmation and select Confirm removal.
3. Review Students awaiting reassignment. A student losing their last individually assigned teacher stays Admin-only until Admin saves replacement assignments or explicitly saves an empty selection to use course-wide access. For a course with no remaining faculty, assign another teacher through Courses.
4. The disabled account remains in Removed faculty to preserve the history of scores and actions. The same username stays reserved. Use Restore with a new password if the teacher returns. No previous access is automatically restored.

History includes staff activity, sign-ins and failures, record changes, imports, exports and password reset outcomes. Technical HTTP entries record the route pattern and status. Passwords are excluded. Do not type private data in free-text correction reasons. No application role can edit or delete events. PostgreSQL blocks UPDATE, DELETE and TRUNCATE on the history table. Record purges preserve registration references and log entries. Operators with database ownership or host control could still disable protection or replace the database. For stronger independent retention, copy encrypted backups and logs to controlled external write-once storage. Prior backups and application history have different retention rules.

## IndiaAI CSV

1. Create the matching courses and batches first. For the included fictional Sample.csv, create Data Curator Assistant and Data Annotator Assistant with admission windows covering 21 December 2026.
2. Open Import. Use Preview IndiaAI file. The default template has the same 14 headers as the supplied CSV. Preserve Registration ID, and separate multiple choices with semicolons.
3. Confirm the proposed batches. The importer uses the source Submitted At date in Indian time. Every selected batch must accept the dates shown. Split files by intake if one course spans several batches.
4. Confirm import. Two sample students with two choices each produce four applications. Re-importing the same registration IDs into the same batches skips existing records including archived ones. A different ID matching an existing name and phone requires review. Use the same registration ID for the same source registration.
5. Open an application and expand IndiaAI registration details as Admin to review the 14 source values. Document references and sync status are text only. No files are downloaded or synchronized. The separate student ID is generated internally. This dedicated format saves original fields separately from manual custom fields.
6. Each batch has its own entry in Import history. Reverse unchanged applications there if needed. Review the other selected batches separately.

Open Courses and search for the existing batch before creating another. Select Edit course or New course. Tick existing teachers or expand Add new faculty and supply a username and password twice. Save course creates the account and assigns it in the same transaction. Enter one new teacher per save. Edit again to create another. Individual assignments still override the course roster. Use Add student on the course card to preselect the course. Application counts can be zero. The two chart panels rely on enrollments.

Use OFFICE-DEPLOYMENT.md for the dedicated K3s deployment. Compose updates do not convert existing installations to Kubernetes.

Windows launcher revision. Use running Docker Desktop with Linux containers and current Compose v2. This version stays on the selected local Windows engine and does not install WSL. Ignore the WSL fallback instructions below.

## First run on your own computer

Use fictional data for verification. Extract the whole archive into a simple local folder such as C:\CollegeOffice. Keep the extracted files together. This version starts a fresh PostgreSQL volume in the collegeoffice1 project. The 0.2 trial stays separate. Stop the trial first if it occupies port 8790.

1. On Windows 11 x64, start your existing Linux Docker engine and double-click Install-Windows.cmd. Use the same Docker engine on every run. On Ubuntu 24.04 x64 run bash Install-Linux.sh in a terminal. Administrator access and internet are needed for first installation.
2. At the prompt enter a new administrator username, then a strong unique password twice. No characters appear while typing the password. No default account is included. Open http://127.0.0.1:8790/ in a browser.
3. In Settings enter the college name and certificate signer. Add optional profile fields such as Department, Qualification. A leading * makes a field mandatory. Leave fields empty for the first sample import.
4. Under Courses → New course add Python, batch 2026-A, 2026-01-01 to 2026-06-30, fee 500 and pass mark 40. Leave Opens and Closes empty for the demo. These control application dates separately from course duration. Leave Retired unchecked. Add another course with fee zero.
5. Use Import → Other formats to preview Standard.csv, then confirm. The expected result is three applications. Importing the same file again must not create duplicates. Try another empty offering to test reversing an unchanged import through Import history.
6. Select the first student. Enroll, record one full payment, print the receipt, save an exam score of 35 then 75, and complete with today's date. Print the certificate or use Save as PDF. Check Alumni, History, and a review date three years after completion. Completion is based on the latest exam. Unpaid balances do not block completion.
7. Use Register for another course on the record. Select the free course. The existing student is reused automatically. Use another student to test withdrawal. Under Edit, assign or restore, give a reason before changing anything. Archive an enrollment and recover it under Recycle Bin. Test correcting a profile and restoring its earlier version.
8. Run Faculty-Windows.cmd or bash Faculty-Linux.sh while the system is running. Assign that login to an offering in Courses. Test in a private browser window. Faculty can view their roster including fee status and enter exams. Individual assignments override course assignments for one enrollment. Other actions are restricted to Admin. Admins can also use Add new faculty on the course form.
9. Run Backup-Windows.cmd or bash Backup-Linux.sh. Refresh the register and check the backup timestamp. Use Stop and Start to verify persistence. Launchers are provided for both platforms. Docker restarts services after an engine restart unless deliberately stopped. Windows or WSL may require login and manual startup. Use native Ubuntu on the Z2 for unattended operation.

## Other formats and historical data

Use trusted English CSV in UTF-8, the first XLSX worksheet, or the first DOCX table. A DOCX with separate Label: value paragraphs can describe one student. Header aliases include Student ID, Applicant Name and Mobile. Save layouts for alternate headings. Keep IDs and phone numbers as text. Imported rows require an ID and name. Manual registration can generate an ID. Duplicate detection uses student ID and offering, so check existing names before generating new IDs. There is no automatic merging by name.

For past records, select the history checkbox, use History.csv and a matching ₹500 course. Dates are YYYY-MM-DD. Include both application date and enrolled date. Optional groups include marks and exam date, payment and amount and paid on, outcome and exit date. Use Cash, UPI or Bank for the full fee. Use Completed or Left for outcomes. Completed requires a passing score. Historical records receive local receipt and certificate identifiers. This imports structured values, not original document files. No PDFs, scans, handwritten forms, macros or ZIP batches. Google Sheets must first be saved as CSV or XLSX. Maximum 1,500 rows and 2 MB per file. A conflict cancels the batch.

## Operational safeguards

- Application dates filter the register. Registration and completion charts use enrollment dates and ignore the status filter. Batch labels should include the year. The completion denominator includes withdrawals. Exported Excel reflects the register filters. Certificates and receipts print from the browser.
- Close a course to prevent further applications. Removing an unused course is permanent. Changes to pass mark, fees and retention years apply to new applications. Shared profile edits affect all enrollments. Restore a previous enrollment to recover its status and exam attempts. Posted fees require a separate reversal. Reopening or reissuing increments the certificate identifier. Previously printed copies cannot be recalled.
- The 24-month recovery period is capped by the three-year hold from actual exit. Retention review is manual. Unsuccessful applications and open records have no automatic purge date. Soft-deleted records may remain stored after the recovery window until the office applies its retention policy. Backup copies rotate separately.
- Failed sign-ins are recorded by Django Axes. Six failures trigger temporary lockout. The activity page covers successful sessions, applications, modifications, imports, exports and changes to settings. The audit database is not immutable against database administrators.
- The application uses a single exam score out of 100. No attendance, student accounts, email, direct Sheets synchronization, AI, Power BI or remote access. No external network is required during normal operation.

## Maintenance

Use the matching Start, Stop, Backup, Faculty and Update launchers. Update uses a newly extracted release in a fresh folder, first backs up the running v1 database and then builds the supplied code and runs migrations. It does not download new releases. Keep the previous folder and backup. Do not delete volumes. For recovery use OPERATIONS.md. If installation stops, retain the first error text, check Docker status, network, available storage and port 8790. Do not share office.env.

See OPERATIONS.md before enabling staff Wi-Fi and TESTS.md for verification results.
