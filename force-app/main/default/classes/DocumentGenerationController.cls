public with sharing class DocumentGenerationController {

    @AuraEnabled
    public static Id generateDocument(
        Id opportunityId,
        Id templateId
    ) {
        return DocumentGenerationService.createGeneratedDocument(
            opportunityId,
            templateId
        );
    }
}