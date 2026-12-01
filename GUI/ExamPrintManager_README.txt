EXAM PRINT MANAGER - VERSION 2 (REAL PRINTING)
Windows PowerShell 5.1 / Windows Forms / SumatraPDF

IMPORTANT: This version submits real print jobs after confirmation.
It is not the earlier test-only prototype.

1. Open Windows PowerShell in the folder and run:
       .\ExamPrintManager_Beta.ps1
   Windows and university execution policies still apply. The launcher
   does not change or bypass them. The same script is used for the GUI
   and the printing console, so no second script needs to be created.

2. Download and extract portable SumatraPDF if needed:
   https://www.sumatrapdfreader.org/download-free-pdf-viewer
   On Documents and Printer, browse for the executable and select the
   correct installed Windows printer. Set stapling in Windows printer
   preferences before printing. The application requests one copy,
   monochrome and long-edge duplex per job; finishing is driver-controlled.

3. Choose the FR and MC version counts and click Apply version counts.
   Browse for the PDFs. Uncheck any supplementary documents not needed.

4. Version Sequence: choose FR/MC pairs using the drop-down cells. Add,
   remove or reorder rows, or generate every combination. The default
   sequence is the original eight-combination sequence. Intentional
   duplicates are allowed. Check combinations to review the coverage.

5. Preview and Print: enter repetitions and a delay. The default is one
   repetition and zero delay (40 jobs / 8 exams with all default parts).
   Click Preview print sequence. Inspect the order, counts and warnings.
   Preview never sends jobs. Save/Load settings preserves configuration.

6. To print, click Submit print jobs. Review the confirmation dialog;
   No is the default. Required files are validated before submission.
   If you choose Yes, a separate Windows PowerShell console opens and
   the GUI minimizes. The console prints timestamps, job counts, file
   names, process IDs, exit codes and elapsed submission time. It waits
   for each SumatraPDF process before submitting the next file, using the
   same method as the previously tested command-line script.

7. When the console finishes, read the result and press Enter. The GUI
   will reopen. It intentionally waits for the console and has no live
   progress or cancellation controls. Do not launch another batch while
   one is active. If a job fails, check PaperCut before retrying: previously
   submitted jobs may still be held. Closing the console is not a way to
   retract jobs already submitted.

8. Verify the held-job count in PaperCut, release the jobs and check the
   physical output. Successful submission does not guarantee correct
   physical printing, stapling or order. A 200-job release previously
   experienced an unexplained partial-printing interruption; prefer
   smaller batches (80 jobs or fewer) until the cause is understood.

FIRST TEST: Use non-confidential placeholder PDFs, 1 FR version, 1 MC
version, disable optional sheets if desired, generate one combination,
and use one repetition. This limits the first real test to two print jobs.

LAYOUT: The window is resizable and tab pages scroll on smaller displays.
The navigation buttons were moved upward to reduce bottom clipping.
Windows Forms rendering and actual printing have not been tested in the
current Linux development environment. The print loop is adapted from the
previously tested standalone script, but this GUI integration is new.

Settings and temporary batch JSON contain paths and configuration only,
not the PDF contents. The temporary plan is deleted after the console exits
normally (or the GUI handles a launch error); an abrupt termination may
leave the file in the Windows temporary directory.
