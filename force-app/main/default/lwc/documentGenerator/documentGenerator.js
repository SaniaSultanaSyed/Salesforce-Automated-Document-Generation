import { LightningElement } from 'lwc';
import generateDocument from '@salesforce/apex/DocumentGenerationController.generateDocument';

export default class DocumentGenerator extends LightningElement {

    opportunityId = '';
    templateId = '';
    message = '';

    handleOpportunityChange(event) {
        this.opportunityId = event.detail.recordId;
    }

    handleTemplateChange(event) {
        this.templateId = event.detail.recordId;
    }

    handleGenerate() {

        if (!this.opportunityId || !this.templateId) {
            this.message = 'Please select both Opportunity and Document Template.';
            return;
        }

        generateDocument({
            opportunityId: this.opportunityId,
            templateId: this.templateId
        })
        .then(result => {
            this.message = 'Document created successfully! Record ID: ' + result;
        })
        .catch(error => {
            this.message = 'Error: ' +
                (error.body?.message || 'Something went wrong.');
        });
    }
}