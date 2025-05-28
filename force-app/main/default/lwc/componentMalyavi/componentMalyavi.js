import { LightningElement } from 'lwc';
import createRequestAndNumbers from '@salesforce/apex/RequestNumberController.createRequestAndNumbers';
import logFieldsMapList from '@salesforce/apex/RequestNumberController.logFieldsMapList';
import createRequestAndNumbersMatrix from '@salesforce/apex/RequestNumberController.createRequestAndNumbersMatrix';

export default class MultiFieldForm extends LightningElement {
    fields = [
        { id: 1, label: 'Field 1', value: 0, readOnly: false ,parentId: null, recordId: null, hash: null, hasParentId: false
            , hasFibonacci: false, fibonacciUpper: 0, fibonacciUnder: 0
        }
    ];

    handleInputChange(event) {
        const index = parseInt(event.target.dataset.index, 10);
        this.fields[index].value = event.target.value;
    }

    get isBatchReady() {
        return this.fields.filter(field => 
            field.readOnly === true &&
            field.hasParentId === true
        ).length === 10;
    }

    handleKeyDown(event) {
        if (event.key === 'Enter') {
            event.preventDefault();
            const index = parseInt(event.target.dataset.index, 10);

            this.fields[index].readOnly = true;

            if (this.fields.length < 10 && index === this.fields.length - 1) {
                const nextId = this.fields.length + 1;
                this.fields.push({
                    id: nextId,
                    label: `Field ${nextId}`,
                    value: 0,
                    readOnly: false,

                    parentId:null,
                    recordId:null,
                    hash:null,
                    hasParentId:false,
                    hasFibonacci:false,
                    fibonacciUpper:0,
                    fibonacciUnder:0
                });
            }

            this.fields = [...this.fields];
        }
    }

    handleSubmit() {
        const arraySent = this.fields
                        .map(field => field.value)
                        .filter(value => !isNaN(value));

        createRequestAndNumbers({ numbers: arraySent })
            .then(result => {
                console.log('RequestNumber__c created list');
                 for (let i = 0; i < result.length; i++) {
                    this.fields[i].readOnly = true;
                    this.fields[i].hasParentId = true;
                    this.fields[i].value = result[i].value__c;
                    this.fields[i].parentId = result[i].Id;
                    this.fields[i].hash = result[i].Hash__c;
                }
                this.fields = [...this.fields];
                console.log('All Ok');
            })
            .catch(error => {
                console.error('Error:', error);
            });
    }

    async handleMatrix() {
        console.log('Sent pressed: ', JSON.stringify(this.fields));

        try {
            const result = await createRequestAndNumbersMatrix({ numbers: JSON.stringify(this.fields) });
            this.fields = [...result];
            console.log('Resultado:', result);
        } catch (error) {
            console.error('Error al llamar createRequestAndNumbersMatrix:', error);
            console.log('returned: ', result);
        }
    }

    async sendBatch() {
        const arraySent = this.fields
                    .map(field => field.parentId);

        console.log('Contenido de mapById:', arraySent);
        try {
            var results = await logFieldsMapList({ terms: arraySent });
            this.fields.length = 0;
            
            console.log('mE Lllegan valores:', results.length);

            for (let i = 0; i < results.length; i++) {
                this.fields.push({
                    id: i,
                    label: `Field ${i+1}`,
                    value: results[i].value,
                    readOnly: true,
                    hash:  results[i].hash,
                    hasParentId: true,
                    parentId: results[i].requestNumber,
                    hasFibonacci: true,
                    fibonacciUpper: results[i].fibonacciUpper,
                    fibonacciUnder: results[i].fibonacciUnder
                });
            }
            console.log('Salgo del for');
            this.fields = [...this.fields];
        }
        catch (error) {
            console.error('Error sending map:', error);
        }
    }
}