public with sharing class RequestNumberController {

    @AuraEnabled
    public static Id createRequestAndNumbers(List<Decimal> numbers) {
        
        if (numbers == null || numbers.isEmpty()) {
            throw new AuraHandledException('Input list "fields" is empty.');
        }

        RequestNumber__c request = new RequestNumber__c();
        insert request;

        List<Number__c> numbersToInsert = new List<Number__c>();

        Integer maxCount = Math.min(numbers.size(), 10);

        for (Integer i = 0; i < maxCount; i++) {
            Number__c num = new Number__c();
            num.Value__c = numbers[i];
            num.RequestNumber__c = request.Id;
            numbersToInsert.add(num);
        }

        insert numbersToInsert;
        return request.Id;
    }
}
