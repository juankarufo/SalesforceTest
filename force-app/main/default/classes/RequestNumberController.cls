public with sharing class RequestNumberController {

    @AuraEnabled
    public static List<Number__c> createRequestAndNumbers(List<Decimal> numbers) {
        
        if (numbers == null || numbers.isEmpty()) {
            throw new AuraHandledException('Input list "fields" is empty.');
        }

        RequestNumber__c request = new RequestNumber__c();
        insert request;

        List<Number__c> numbersToInsert = new List<Number__c>();

        Integer maxCount = Math.min(numbers.size(), 10);

        String valueString;
        Blob input;
        Blob hash;
        String hashString;

        for (Integer i = 0; i < maxCount; i++) {
            valueString = String.valueOf(numbers[i]);
            input = Blob.valueOf(valueString);
            hash = Crypto.generateDigest('SHA-1', input);
            hashString = EncodingUtil.convertToHex(hash);

            Number__c num = new Number__c();
            num.Value__c = numbers[i];
            num.Hash__c = hashString;
            num.RequestNumber__c = request.Id;
            numbersToInsert.add(num);
        }

        insert numbersToInsert;
        return numbersToInsert;
    }

    @AuraEnabled
    public static List<Number__c> logFieldsMapList(List<String> terms) {
        if (terms == null || terms.isEmpty()) {
            throw new AuraHandledException('Input list "terms" is empty.');
        }
        System.debug('***Recibo: ' + terms);
        List<Number__c> result = [
            SELECT Id, value__c, Hash__c, RequestNumber__c
            FROM Number__c
            WHERE Id in :terms
        ];

        System.debug('***Cantidad de registros encontrados: ' + result.size());

        return result;
    }
}

