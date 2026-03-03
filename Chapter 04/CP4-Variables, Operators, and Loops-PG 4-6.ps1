
#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#
#Variable                               #Data Type#
#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-

$name = "Michael"                          #String
$Number = 42                               #Integer
$Price = 19.99                             #Double
$isadmin = $true                           #Bool
$Fruits = @("Apple","Banana","Orange")     #Array



$Name.GetType()       #String
$Number.GetType()      #Int32
$Price.GetType()      #Double
$isadmin.GetType()     #Bool
$Fruits.GetType()     #Object[]


#Create an array of different object types
$arrayofobjects = 12, "Word", (Get-Date)

$arrayofobjects.GetType()   

$arrayofobjects | get-member | select-object TypeName -Unique

#TypeName
#--------
#System.Int32
#System.String
#System.DateTime




[int]$number = 12

$number = "123456789" # The string is converted to an integer

$Number = "This is a string" #This will throw an error because $number is defined as an integer

Write-Output "The Name of the User is $Name with the Number $Number"