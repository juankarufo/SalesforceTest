import { LightningElement } from 'lwc';
import createRequestAndNumbers from '@salesforce/apex/RequestNumberController.createRequestAndNumbers';

export default class MultiFieldForm extends LightningElement {
    fields = [
        { order: 1, label: 'Field 1', value: 0, readOnly: false ,parentId: null, recordId: null, hash: null, hasRecordId: false}
    ];

    handleInputChange(event) {
        const index = parseInt(event.target.dataset.index, 10);
        this.fields[index].value = parseFloat(event.target.value);;
    }

    handleKeyDown(event) {
        if (event.key === 'Enter') {
            event.preventDefault();
            const index = parseInt(event.target.dataset.index, 10);

            this.fields[index].readOnly = true;

            if (this.fields.length < 10 && index === this.fields.length - 1) {
                const nextId = this.fields.length + 1;
                this.fields.push({
                    order: nextId,
                    label: `Field ${nextId}`,
                    value: 0,
                    readOnly: false
                });
            }

            this.fields = [...this.fields];
        }
    }

    async handleSubmit() {
        console.log('Pulso el puto boton');
        const arraySent = this.fields
            .map(field => ({
                order: field.order,
                value: field.value,
                recordId: field.recordId,
                hasRecordId: !!field.hasRecordId
            }));
        console.log('Array to send:', JSON.stringify(arraySent));
        
        const result = await createRequestAndNumbers({ numbers: arraySent })
            .then(result => {
                 for (let i = 0; i < result.length; i++) {
                    console.log('entra en for');
                    this.fields[i].readOnly = true;
                    this.fields[i].hasRecordId = true;
                    this.fields[i].value = result[i].value__c;
                    this.fields[i].recordId = result[i].Id;
                    this.fields[i].hash = result[i].Hash__c;
                    this.fields[i].parentId = result[i].RequestNumber__c;
                }
                this.fields = [...this.fields];
                console.log('All Ok!');
            })
            .catch(error => {
                console.error('Error:', error);
            });
    }
}