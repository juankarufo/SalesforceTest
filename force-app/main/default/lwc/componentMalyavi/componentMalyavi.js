import { LightningElement } from 'lwc';
import createRequestAndNumbers from '@salesforce/apex/RequestNumberController.createRequestAndNumbers';

export default class MultiFieldForm extends LightningElement {
    fields = [
        { id: 1, label: 'Field 1', value: '0', readOnly: false }
    ];

    handleInputChange(event) {
        const index = parseInt(event.target.dataset.index, 10);
        this.fields[index].value = event.target.value;
    }

    handleKeyDown(event) {
        if (event.key === 'Enter') {
            event.preventDefault();
            const index = parseInt(event.target.dataset.index, 10);

            // Set current field to read-only
            this.fields[index].readOnly = true;

            // Add next field if under 10 fields and it doesn't already exist
            if (this.fields.length < 10 && index === this.fields.length - 1) {
                const nextId = this.fields.length + 1;
                this.fields.push({
                    id: nextId,
                    label: `Field ${nextId}`,
                    value: '0',
                    readOnly: false
                });
            }

            // Trigger reactivity
            this.fields = [...this.fields];
        }
    }

    handleSubmit() {
    const arraySent = this.fields
                        .map(field => field.value)
                        .filter(value => !isNaN(value));

        createRequestAndNumbers({ numbers: arraySent })
            .then(result => {
                console.log('RequestNumber__c created with ID:', result);
            })
            .catch(error => {
                console.error('Error:', error);
            });
    }
}