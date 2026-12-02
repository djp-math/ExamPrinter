EXAM PRINT MANAGER - BETA / DEVELOPMENT
AI Usage: This file was created by ChatGPT.
Windows PowerShell 5.1 / Windows Forms / SumatraPDF

IMPORTANT: This development build is in TEST MODE. The print button
opens a separate PowerShell console that simulates every planned job.
No print jobs are submitted and SumatraPDF is never launched. The
actual printing code is retained but disabled. Use the tested main branch for actual
printing. No Python or additional libraries are required.

1. GET STARTED
   Download the application files and keep the BAT launcher and PS1
   script together in a local folder. If downloading a ZIP, review
   the source. If permitted by your institution, right-click the ZIP,
   select Properties > General > Unblock (if present), apply, then
   extract it. For already extracted trusted files, their individual
   Properties windows may offer the same option.

   Double-click Launch_ExamPrintManager.bat, or open Windows PowerShell
   and run the following (replace the example folder with your own):

       cd "C:\ExamPrintManager"
       .\ExamPrintManager_Beta.ps1

   Windows and university execution policies still apply. If an
   enforced signing or execution policy prevents launch, contact IT.
   Do not disable or bypass security policies. The same script runs
   the GUI and the printing console; the standalone script is not
   needed.

2. DOCUMENTS AND PRINTER
   Download the portable version of SumatraPDF for your Windows
   architecture from its official site and extract the executable:
   https://www.sumatrapdfreader.org/download-free-pdf-viewer

   Exam Print Manager has been tested with SumatraPDF version 3.6.1.
   Direct download of the tested 64-bit Windows portable ZIP:
   https://www.sumatrapdfreader.org/dl/rel/3.6.1/SumatraPDF-3.6.1-64.zip
   Extract the ZIP and select the executable inside it, not the ZIP
   itself or the separate installer download.

   Executable validation checks that the selected file exists, has an
   .exe extension, and has Windows Product Name and File Description
   metadata both identifying SumatraPDF. Executable names ending in
   install.exe or installer.exe (case-insensitive) are also rejected,
   because installer builds may share the application's metadata. Other
   filenames may be changed. These checks do not launch the executable
   and are enforced during preview, final validation and worker startup
   in both modes. Missing or mismatched metadata blocks submission.
   Metadata can be forged and does not verify authenticity or integrity;
   the filename check cannot identify every renamed installer. Always
   obtain SumatraPDF from a trusted source and select the extracted
   portable or installed application, not its installer.

   In the first tab, browse for the executable and select the correct
   installed Windows printer (Clemson EmployeePrinting if applicable).
   In Windows printer preferences, choose the desired stapling position.
   Each job requests one copy, black-and-white and long-edge duplex.
   Other finishing options are controlled by the printer driver.
   Use a printer with the appropriate finishing hardware.

   Choose the FR and MC version counts, then click Apply version counts.
   Browse for each required PDF. Uncheck supplementary sheets you do
   not need. The PDFs can be stored anywhere accessible on your PC.

3. VERSION SEQUENCE
   Each row represents one complete packet. Choose FR/MC versions
   from the drop-down menus. Add, remove or reorder rows, or use
   Auto-generate combinations to include every pairing once. Use
   Check combinations to review coverage. Intentional duplicates are
   allowed. The default sequence contains eight distinct combinations.

4. PREVIEW AND PRINT
   Set the number of repetitions (cycles of the complete sequence)
   and delay in seconds. The default is one repetition and zero delay
   (40 jobs / 8 packets with the default configuration). Click Preview
   print sequence and inspect the order, counts, file statuses and
   warnings. Preview does not send jobs. Submission starts disabled
   and is enabled only after a valid, current preview. Changing the
   printer, executable, version counts, selected files, supplementary
   sheet options, combination order, repetitions or delay invalidates
   the preview and disables submission. Loading settings does too.
   Saving settings, changing verbose debugging, opening Logs, switching
   tabs and resizing do not invalidate an otherwise unchanged preview.

   Blocking errors (missing/invalid required paths, invalid printer name,
   unapplied counts, empty sequence or more than 1,000 jobs) prevent
   submission. A calculable but blocked batch still shows its preview.
   Advisory warnings (missing/duplicate combinations, an unrecognized
   printer name or large batches within the limit) do not block it.
   A current valid preview is retained after a completed batch and
   may be reused; every submission still requires confirmation.
   Save/Load settings preserves configuration, not PDF contents.

   Click Simulate print submission and review the confirmation dialog;
   No is the default. Before confirmation and again after Yes, the
   current configuration is compared with the reviewed preview and
   the required paths are rechecked. A validation failure clears the
   preview and disables submission; execution errors (such as a failed
   log write or console launch) do not automatically invalidate it.
   Choosing Yes with a valid configuration minimizes the GUI and opens a PowerShell
   console with a TEST MODE banner, timestamps, job counters, filenames
   and elapsed simulation time. The configured delay is honored; with
   zero delay the simulation finishes quickly. Simulated process start
   and exit messages use SIMULATED placeholders, never invented numeric
   process IDs or exit codes. SumatraPDF is not launched and no jobs are
   submitted. Press Enter in the console to return to the GUI. There
   is no additional success pop-up. Keep both windows open during the
   simulation. The real-print submission and release guidance below
   applies to the real printing version on main.

   BATCH SIZE: 1-80 jobs: no size warning; 81-300: large batch
   warning; 301-1,000: very large batch warning. Over 1,000 jobs
   can be previewed, but the submit/simulate button remains disabled. The limit
   is checked again by the worker using the actual sequence length
   and repetition count. These are application precautions, not
   established printer or PaperCut capacity limits.

   LOGGING AND DEBUGGING: The Verbose debugging checkbox is off by
   default. Enable it to display process IDs and exit codes in real
   printing, or simulated process start and exit messages in test mode.
   Nonzero
   exit codes and other errors are always reported. The preference
   is saved with settings; older settings default to unchecked.
   The Open Logs button opens the Logs subfolder next to the script
   in Windows File Explorer (creating it if needed).

   Every confirmed batch that starts a worker creates a timestamped
   text file in Logs, with a Simulation_ or Real_ filename prefix.
   Logs record the selected printer, batch settings, job attempts,
   filenames, available real process IDs and exit codes, failures,
   completed counts and elapsed time, regardless of the checkbox.
   Entries are written incrementally. If the application cannot
   create the log, the batch does not begin. A log-write failure
   stops further submission; an already launched job may complete.
   A missing final outcome indicates a potentially interrupted batch.
   Simulation logs mirror the three per-job entries in real-print logs
   (attempt, process start and process exit), with explicit SIMULATED
   placeholders. This permits conservative log-size comparisons without
   inventing numeric process IDs or exit codes. Simulation logs report
   zero actual print jobs submitted. Real success counts
   are based on SumatraPDF exit code 0, not verified PaperCut
   acceptance or physical output. Logs are not created by Preview
   alone or by declining confirmation.

5. DURING SUBMISSION
   Leave Exam Print Manager and all associated PowerShell windows open
   until the console confirms submission has finished. Minimizing them
   is fine. Do not start another batch while one is active. The GUI
   intentionally waits for the printing console. Closing a window
   prematurely can leave an incomplete batch; it does not retract
   jobs that have already been submitted. Read the result and press
   Enter to return to the GUI.

6. BEFORE RELEASING JOBS
   After the console reports completion, wait for PaperCut notifications
   to stop appearing. Notifications may continue after the script ends;
   their absence alone is not proof that every job was accepted.
   Verify that the number of held jobs in PaperCut matches the expected
   count. If it does not, investigate before release. Check the current
   job-retention policy for your print queue rather than assuming jobs
   will remain held indefinitely.

7. DURING PHYSICAL PRINTING
   Release the verified batch together at a suitable printer. Stay
   near the printer so you can respond promptly to unexpected behavior.
   Check that packets are complete, in the intended order and stapled
   correctly. Successful submission is not confirmation of successful
   physical printing.

   If printing stops or the output is incorrect, check the queue and
   physical output before retrying to avoid duplicates. Note the printer,
   approximate time and affected document if IT assistance is needed.

   LARGE BATCHES: Zero-delay submission worked in multiple Clemson
   tests, including a 120-job GUI test. One 200-job release stopped
   unexpectedly after partially printing an FR exam and producing
   supplementary sheets out of order. The cause is unknown. Consider
   smaller batches (80 jobs or fewer) as a precaution; this is not an
   established PaperCut limit. The current development build also
   recommends no more than 300 jobs and blocks batches above 1,000.
   A small initial test is recommended whenever the printer or
   configuration changes.

FIRST TEST: Use non-confidential placeholder PDFs, one FR version, one
MC version, no optional sheets, one generated combination and one
repetition. The preview should show two planned print jobs. In this
build, confirming the simulation sends zero actual jobs.

LAYOUT: The window is resizable and tab pages scroll on smaller
displays. The current beta has been tested by an instructor at Clemson;
the development changes require Windows testing before merging.
No printing or Windows Forms testing is performed by this update.

PRIVACY: Saved settings and temporary batch JSON contain paths and
configuration, not PDF contents. The temporary plan is removed after
the console exits normally or the GUI handles a launch error. Abrupt
termination may leave the plan in the Windows temporary directory.
Logs can contain printer names, filenames and error details (which may
include local paths). Keep them private. The repository ignores GUI/Logs.
Do not publish actual exam files, logs or settings with personal paths.

WORDING EDITS: See ExamPrintManager_UI_Text.txt for the editable text
inventory. It is a reference, not a runtime configuration file. Edit
the wording there and send it to the maintainer for corresponding
source changes. Keep IDs and dynamic placeholders intact.
