public class DocumentGenerationService {

    @AuraEnabled
    public static Id createGeneratedDocument(
        Id opportunityId,
        Id templateId
    ) {
        if (opportunityId == null || templateId == null) {
            throw new AuraHandledException(
                'Opportunity and Template are required.'
            );
        }

        Opportunity opp = [
            SELECT Id, AccountId
            FROM Opportunity
            WHERE Id = :opportunityId
            LIMIT 1
        ];

        Generated_Document__c doc =
            new Generated_Document__c();

        doc.Opportunity__c = opp.Id;
        doc.Account__c = opp.AccountId;
        doc.Document_Template__c = templateId;
        doc.Document_Status__c = 'Draft';
        doc.Document_Category__c = 'Contract';
        doc.Generated_Date__c = System.now();
        doc.Version_Number__c = 1;

        insert doc;

        return doc.Id;
    }
}