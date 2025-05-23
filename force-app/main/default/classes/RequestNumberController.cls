public with sharing class RequestNumberController {

    public class FieldInputDTO {
        @AuraEnabled public Integer order;
        @AuraEnabled public Decimal value;
    }
    

    @AuraEnabled
    public static List<Number__c> createRequestAndNumbers(List<FieldInputDTO> numbers) {
        
        if (numbers == null || numbers.isEmpty()) {
            throw new AuraHandledException('Input list "fields" is empty.');
        }

        List<FieldInputDTO> withRecordId = new List<FieldInputDTO>();
        for (FieldInputDTO item : numbers) {
            if (item.hasRecordId) {
                withRecordId.add(item);
            }
        }
        List<FieldInputDTO> withoutRecordId = new List<FieldInputDTO>();
        for (FieldInputDTO item : numbers) {
            if (!item.hasRecordId) {
                withoutRecordId.add(item);
            }
        }

        Id listRecordId;
        if (withRecordId.isEmpty()) {
            RequestNumber__c request = new RequestNumber__c();
            insert request;
            listRecordId = request.Id;
        } else if (withRecordId[0].recordId != null) {
            listRecordId = Id.valueOf(withRecordId[0].recordId);
        } else {
            throw new AuraHandledException('The recordId in withRecordId[0] is null.');
        }

        if (String.isBlank(listRecordId)) {
            throw new AuraHandledException('listRecordId is empty.');
        }
        

        String valueString;
        Blob input;
        Blob hash;
        String hashString;
        
        List<Number__c> numbersToInsert = new List<Number__c>();
        for (FieldInputDTO item : withoutRecordId) {
            valueString = String.valueOf(item.value);
            input = Blob.valueOf(valueString);
            hash = Crypto.generateDigest('SHA-1', input);
            hashString = EncodingUtil.convertToHex(hash);

            Number__c num = new Number__c();
            num.Value__c = item.value;
            num.Hash__c = hashString;
            num.RequestNumber__c = listRecordId;
            numbersToInsert.add(num);
        }

        insert numbersToInsert;

        List<Number__c> result = [
            SELECT Id, Value__c, Hash__c, RequestNumber__c
            FROM Number__c
            WHERE RequestNumber__c = :listRecordId
        ];

        return result;
        
    }
}
