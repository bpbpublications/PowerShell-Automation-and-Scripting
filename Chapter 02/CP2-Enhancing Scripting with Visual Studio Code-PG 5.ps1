#Create the directory 

New-Item -Path "C:\PowerShell Workspace Demo" -ItemType Directory 

#Create the first file with text content 

New-Item -Path "C:\PowerShell Workspace Demo\File1.txt" -ItemType File -Value "This is the content of File1." 

#Create the second file with text content

New-Item -Path "C:\PowerShell Workspace Demo\File2.txt" -ItemType File -Value 
"This is the content of File2."
