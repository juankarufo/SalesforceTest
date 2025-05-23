import { LightningElement } from 'lwc';
import createRequestAndNumbers from '@salesforce/apex/RequestNumberController.createRequestAndNumbers';
import logFieldsMapList from '@salesforce/apex/RequestNumberController.logFieldsMapList';

export default class MultiFieldForm extends LightningElement {
    fields = [
        { id: 1, label: 'Field 1', value: '0', readOnly: false ,recordId: null, hash: null, hasRecordId: false}
    ];

    handleInputChange(event) {
        const index = parseInt(event.target.dataset.index, 10);
        this.fields[index].value = event.target.value;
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
                    value: '0',
                    readOnly: false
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
                    this.fields[i].hasRecordId = true;
                    this.fields[i].value = result[i].value__c;
                    this.fields[i].recordId = result[i].Id;
                    this.fields[i].hash = result[i].Hash__c;
                }
                this.fields = [...this.fields];
                console.log('All Ok');
            })
            .catch(error => {
                console.error('Error:', error);
            });
    }

    async sendBatch() {
        const arraySent = this.fields
                    .map(field => field.recordId);

        console.log('Contenido de mapById:', arraySent);
        try {
            await logFieldsMapList({ terms: arraySent });
        } catch (error) {
            console.error('Error sending map:', error);
        }
    }
}