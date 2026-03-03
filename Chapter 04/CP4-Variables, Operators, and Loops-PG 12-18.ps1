#Loops in PowerShell

# sample syntax of for loop
for(<initialization>; <condition>; <increment/decrement>)
{
    # Code to be executed in each iteration
}

# Example: Print numbers from 1 to 5
for($i = 1; $i -le 5; $i++)
{
    Write-Output "Iteration $i"
}

#foreach loop

$names = @("Ahmed", "Michael", "Mateo", "Katharina", "Peter S", "Peter M")

foreach($name in $names)
{
    Write-Output "Hello, $name!"
}

#Output : 
#Hello, Ahmed!
#Hello, Michael!
#Hello, Mateo!
#Hello, Katharina!
#Hello, Peter S!
#Hello, Peter M!



#while loop

$i = 5

while($i -gt 0)
{
    Write-Output "Countdown: $i"
    $i-- # decrease $i each time
}



#do-while loop

do {
    [int]$userinput = Read-Host "Enter a number greater than 10"
} while ($userinput -le 10)

Write-Output "You entered $userinput, which is valid!"

#Output : 

#Enter a number greater than 10: 5
#Enter a number greater than 10: 10
#Enter a number greater than 10: 15
#You entered 15, which is valid!

