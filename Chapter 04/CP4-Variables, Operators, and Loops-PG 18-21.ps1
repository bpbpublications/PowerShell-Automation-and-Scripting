#Conditional Statements

if(<condition>)
{
 <code to run if condition is true>
}
elseif(<another condition>)
{
 <code to run if this condition is true>
}
else
{
 <code to run if none of the above conditions are true>
}


#sample

$number = 3

if($number -gt 0){
    
    Write-Output "Counting from 1 to $number"
    
    for($i=1; $i -le $number; $i++){
        Write-Output $i
    }
}
else{
    Write-Output "Number is not greater than 0."

}

#result : 

#Counting from 1 to 3
#1
#2
#3




#switch statement

switch(<value>){

    <case1> {<code to run if value matches case1>}

    <case2> {<code to run if value matches case2>}

    default {<code to run if no cases match>}
}


#sample

$role = "Editor"

switch($role){

    "Admin" {Write-Output "You have full access."}

    "Editor" {Write-Output "You can edit content."}

    "Viewer" {Write-Output "You can only view content."}

    default {Write-Output "Unknown role."}
}

#Output : You can edit content.