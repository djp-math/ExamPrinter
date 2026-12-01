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

CAUTION: I advise starting with repetitions 1 to make sure that everything prints correctly. See the comment below. Also, be careful about doing a large number of repetitions in case the very large number of jobs causes a problem with PaperCut. I have had no problems with using around 200 jobs.

*Go to your printer settings for the EmployeePrinting in Windows and change the settings to print 1 copy in black-and-white, 2-sided the correct way, and to staple in the top left corner. Do not forgot to do this or else the exams may not print correctly!*

6. Open Windows Powershell, and type ``cd (same path used for $ExamFolder above)'' and press Enter.

7. Type ``.\final_exam_print.ps1'' and press Enter

8. The console should include a confirmation message displaying the total number of exams and total number of print jobs being submitted. Press "y" and then enter.

9. Leave the computer on and wait until every single job is submitted. Do not close powershell (you can minimize it) or connect to a printer. Once all jobs are submitted, I suggest waiting a few minutes before going to the printer. (If you can see Papercut pop-ups, wait until all the pop-ups are done.)


Keep in mind that the jobs in PaperCut will be deleted in a hour.

10. Access a printer with a stapler and release all jobs. *Stay be the printer while printing to make sure that it is printing correctly.*

# GUI Version

A version with a UI can be found at ExamPrintManager_Beta.ps1. You still need to have access to SumatraPDF.

