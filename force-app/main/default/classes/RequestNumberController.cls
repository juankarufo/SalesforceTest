public with sharing class RequestNumberController {

    public class FieldInputDTO {
        @AuraEnabled public Integer id;
        @AuraEnabled public String label;
        @AuraEnabled public Integer value;
        @AuraEnabled public Boolean readOnly;
        @AuraEnabled public String parentId;
        @AuraEnabled public String recordId;
        @AuraEnabled public String hash;
        @AuraEnabled public Boolean hasParentId;
        @AuraEnabled public Boolean hasFibonacci;
        @AuraEnabled public Decimal fibonacciUpper;
        @AuraEnabled public Decimal fibonacciUnder;
    }


    public class FieldWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String requestNumber;
        @AuraEnabled public Decimal value;
        @AuraEnabled public String hash;
        @AuraEnabled public Integer fibonacciUpper;
        @AuraEnabled public Integer fibonacciUnder;

        public FieldWrapper(Id id, String req, Decimal val, String hash, Integer under, Integer upper) {
            this.id = id;
            this.requestNumber = req;
            this.value = val;
            this.hash = hash;
            this.fibonacciUnder = under;
            this.fibonacciUpper = upper;
        }
    }

    private static List<Integer> getNearestFibonacci(Integer value) {
        if (value == null || value <= 0) {
            return new List<Integer>{0, 1};
        }
        Integer a = 0;
        Integer b = 1;

        while (b < value) {
            Integer next = a + b;
            a = b;
            b = next;
        }

        return new List<Integer>{a, b};
    }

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

    @AuraEnabled(cacheable=false)
    public static List<FieldInputDTO> createRequestAndNumbersMatrix(String numbers) {
        
        List<FieldInputDTO> fields;

        try {
            fields = (List<FieldInputDTO>) JSON.deserialize(numbers, List<FieldInputDTO>.class);
        } catch (Exception e) {
            throw new AuraHandledException('***Invalid JSON input: ' + e.getMessage());
        }
        
        if (fields == null || fields.isEmpty()) {
            throw new AuraHandledException('***Input list "fields" is empty.');
        }
        System.debug('***MatrixReceived: ' + fields);

        List<FieldInputDTO> withRecordId = new List<FieldInputDTO>();
        for (FieldInputDTO item : fields) {
            if (item.parentId != null && item.hasParentId != null  && item.hasParentId) {
                withRecordId.add(item);
            }
        }
        
        Id listRecordId;
        if (withRecordId.isEmpty()) {
            RequestNumber__c request = new RequestNumber__c();
            insert request;
            listRecordId = request.Id;
        } else if (withRecordId[0].recordId != null) {
            listRecordId = Id.valueOf(withRecordId[0].parentId);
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

        for (Integer i = 0; i < fields.size(); i++) {
            if( fields[i].hasParentId != null && !fields[i].hasParentId && fields[i].readOnly)
            {
                valueString = String.valueOf(fields[i].value);
                input = Blob.valueOf(valueString);
                hash = Crypto.generateDigest('SHA-1', input);
                hashString = EncodingUtil.convertToHex(hash);
    
                Number__c num = new Number__c();
                num.Value__c = fields[i].value;
                num.Hash__c = hashString;
                num.RequestNumber__c = listRecordId;
                System.debug('***listRecordId: ' + listRecordId);
                System.debug('***BeforeInsert Number__c: ' + num);
                insert num;

                fields[i].hash = hashString;
                fields[i].hasParentId = true;
                fields[i].parentId = listRecordId;
                fields[i].recordId = num.Id;
                fields[i].readOnly = true;
            }
        }

        

        return fields;
    }

    @AuraEnabled
    public static List<FieldWrapper> logFieldsMapList(List<Id> terms) {
        if (terms == null || terms.isEmpty()) {
            throw new AuraHandledException('Input list "terms" is empty.');
        }

        List<Number__c> records = [
            SELECT Id, value__c, Hash__c, RequestNumber__c
            FROM Number__c
            WHERE Id in :terms
        ];

        List<FieldWrapper> results = new List<FieldWrapper>();

        for (Number__c record : records) {
            Integer value = (record.value__c != null) ? (Integer)record.value__c : 0;
            List<Integer> fib = getNearestFibonacci(value);

            results.add(new FieldWrapper(
                record.Id,
                record.RequestNumber__c,
                record.value__c,
                record.Hash__c,
                fib[0],
                fib[1]
            ));
        }

        return results;
    }
}

