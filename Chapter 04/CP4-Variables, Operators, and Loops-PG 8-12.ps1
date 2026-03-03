#Operator in PowerShell

#Arithmetic Operators

10 + 2 #results 12
8 - 4 #results 4
2 * 6 #results 12
10 / 2 #results 5
10 % 3 #results 1


#assignment Operators

$x = 5 #results 5
$x += 3 #results 8
$x -= 2 #results 6
$x *= 4 #results 24
$x /= 2 #results 12

#Comparison Operators

10 -eq 10    #results true
5 -ne 6      #results true
10 -gt 5     #results true
3 -lt 8      #results true
6 -ge 6     #results true
4 -le 5      #results true

#Logical Operators
($true -and $false)   #results false
($true -or $false)    #results true
(-not $true)            #results false
(!$false)             #results true

#string Operators

("Hello" -like "H*")   #results true
("PowerShell" -notlike "p*") #results false
("abc123" -match "\d+")  #results true
("abc123" -match "123")  #results true
("abc" -notmatch "\d+") #results true
("Hello" -replace "l", "x")  #results Hexxo


