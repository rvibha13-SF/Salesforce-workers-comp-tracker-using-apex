/**
 * Employee Claim trigger Helper
 * Contains utility logic called by the EmployeeClaimTriggerHandler and other classes
 */
public with sharing class EmployeeClaimHelper {
 
public static Set<Id> getEmployeeIds (List<Employee_Claim__c> employeeClaims)
{
        Set<Id> employeeIds = new Set<Id>();
        for(Employee_Claim__c ec : employeeClaims)
        {
                    employeeIds.add(ec.Employee_Name__c);
        }
        return employeeIds;
}

public static void calculateEmployeeTotals(Set<Id> employeeIds) {

List<Employee_Claim__c> selectedECRecords= [SELECT Employee_Name__c,Claim_Number__r.Settlement_Amount__c FROM Employee_Claim__c WHERE Employee_Name__c IN : employeeIds];

Map<Id, Decimal> settlementTotals = new Map<Id, Decimal>();
Map<Id, Integer> claimCounts = new Map<Id, Integer>();


for (Employee_Claim__c ec : selectedECRecords) {

    if (settlementTotals.containsKey(ec.Employee_Name__c)) 
        {
            Decimal Total = settlementTotals.get(ec.Employee_Name__c) + ec.Claim_Number__r.Settlement_Amount__c;
            settlementTotals.put(ec.Employee_Name__c, Total);
            claimCounts.put(ec.Employee_Name__c, claimCounts.get(ec.Employee_Name__c) + 1 );
        }
  
        else{
            settlementTotals.put(ec.Employee_Name__c, ec.Claim_Number__r.Settlement_Amount__c);
            claimCounts.put(ec.Employee_Name__c,1);
    }
}

List<Employee__c> employeesToUpdate = new List<Employee__c>();

for ( Id empId : employeeIds)
{
    Employee__c emp = new Employee__c(Id = empId);
    emp.Total_Claims__c = claimCounts.get(empId);
    emp.Total_Settlement_Amount__c = settlementTotals.get(empId);

    employeesToUpdate.add(emp);


}
   update employeesToUpdate;
}
     
}