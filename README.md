# Exam Printer - How-To

0. Put all of the exam materials (Bubble sheet, formula sheet, FR and MC versions) in a single folder.

1. Download the portable SumatraPDF for Windows 64-bit systems: https://www.sumatrapdfreader.org/download-free-pdf-viewer
   
This is a ZIP folder containing a single EXE.

Extract in the folder containing the final exam materials.

2. Download the final_exam_print.ps1 file to the folder containing all final exam materials

3. Right-click on the final_exam_print.ps1 file and choose "Edit in Notepad"

4. Change the two "FILL IN"s in Notepad. You may also need to check the printing path.

$Sumatra = "FILLIN" (replace the FILL IN with the exact path to the SumatraPDF EXE)

$Printer = "\\papercut.clemson.edu\EmployeePrinting"

$ExamFolder = "FILLIN" (replace the FILL IN with the path to the folder containing all of the exam materials)

5. Change the $Repetitions variable to be the total number of exams you would like printed divided by 8.

CAUTION: I advise starting with repetitions 1 to make sure that everything prints correctly. See the comment below. Also, be careful about doing a large number of repetitions in case the very large number of jobs causes a problem with PaperCut. One 200-job release experienced an unexplained physical printing interruption. Prefer smaller batches (80 jobs or fewer) as a precaution.

*Go to your printer settings for the EmployeePrinting in Windows and change the settings to print 1 copy in black-and-white, 2-sided the correct way, and to staple in the top left corner. Do not forget to do this or else the exams may not print correctly!*

6. Open Windows Powershell, and type `cd "C:\path\to\your\exam folder"` (replace the example with your exam folder) and press Enter.

7. Type ``.\final_exam_print.ps1'' and press Enter

8. The console should include a confirmation message displaying the total number of exams and total number of print jobs being submitted. Press "y" and then enter.

9. Leave the computer on and all associated PowerShell windows open (minimizing is fine) until submission finishes. Wait until PaperCut notifications stop appearing and verify the expected number of held jobs before release.


Held jobs expire according to the print queue's current retention policy. Verify the applicable policy if you will not release them promptly.

10. Access a printer with a stapler and release the verified batch together. **Stay near the printer** and check completeness, order and stapling. If printing stops unexpectedly, check the queue and physical output before resubmitting to avoid duplicates.

# GUI Version

The [GUI version](GUI/ExamPrintManager_Beta.ps1) uses Windows PowerShell and SumatraPDF. See the [GUI instructions](GUI/ExamPrintManager_README.txt) for installation, preview, submission and release. The [UI wording reference](GUI/ExamPrintManager_UI_Text.txt) is available for proposed text edits.

