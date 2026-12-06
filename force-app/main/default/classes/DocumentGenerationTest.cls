@IsTest
private class DocumentGenerationTest {

    @IsTest
    static void testDocumentGeneration() {

        Account acc = new Account(
            Name = 'Test Account'
        );
        insert acc;

        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opp;

        Document_Template__c template =
            new Document_Template__c(
                Name = 'Test Template',
                Template_Type__c = 'Contract',
                Template_Code__c = 'TEST-001',
                Document_Category__c = 'Legal',
                Active__c = true
            );
        insert template;

        Test.startTest();

        Id documentId =
            DocumentGenerationController.generateDocument(
                opp.Id,
                template.Id
            );

        Test.stopTest();

        Generated_Document__c doc = [
            SELECT Id, Document_Status__c,
                   Opportunity__c, Document_Template__c
            FROM Generated_Document__c
            WHERE Id = :documentId
        ];

        System.assertEquals('Draft', doc.Document_Status__c);
        System.assertEquals(opp.Id, doc.Opportunity__c);
        System.assertEquals(template.Id, doc.Document_Template__c);
    }

    @IsTest
    static void testDocumentApproval() {

        Account acc = new Account(Name = 'Approval Test Account');
        insert acc;

        Opportunity opp = new Opportunity(
            Name = 'Approval Test Opportunity',
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opp;

        Document_Template__c template =
            new Document_Template__c(
                Name = 'Approval Test Template',
                Template_Type__c = 'Contract',
                Template_Code__c = 'TEST-002',
                Document_Category__c = 'Legal',
                Active__c = true
            );
        insert template;

        Generated_Document__c doc =
            new Generated_Document__c(
                Opportunity__c = opp.Id,
                Document_Template__c = template.Id,
                Document_Status__c = 'Draft',
                Document_Category__c = 'Contract'
                
            );
        insert doc;

        Document_Approval__c approval =
            new Document_Approval__c(
                Generated_Document__c = doc.Id,
                Approval_Status__c = 'Pending',
                Approver__c = UserInfo.getUserId()
            );
        insert approval;

        Test.startTest();

        DocumentApprovalController.updateApproval(
            approval.Id,
            'Approved',
            'Looks good'
        );

        Test.stopTest();

        Document_Approval__c result = [
            SELECT Approval_Status__c, Approver_Comments__c
            FROM Document_Approval__c
            WHERE Id = :approval.Id
        ];

        System.assertEquals('Approved', result.Approval_Status__c);
        System.assertEquals('Looks good', result.Approver_Comments__c);
        Boolean invalidDecisionError = false;

try {
    DocumentApprovalController.updateApproval(
        approval.Id,
        'Pending',
        'Invalid decision test'
    );
} catch (AuraHandledException e) {
    invalidDecisionError = true;
}

System.assertEquals(
    true,
    invalidDecisionError,
    'An error should occur for an invalid decision.'
);
        DocumentApprovalController.updateApproval(
    approval.Id,
    'Rejected',
    'Changes required'
);

Document_Approval__c rejectedResult = [
    SELECT Approval_Status__c, Approver_Comments__c
    FROM Document_Approval__c
    WHERE Id = :approval.Id
];

System.assertEquals('Rejected', rejectedResult.Approval_Status__c);
System.assertEquals('Changes required', rejectedResult.Approver_Comments__c);
    }
    @IsTest
static void testMissingApprovalId() {

    Boolean errorReceived = false;

    Test.startTest();

    try {
        DocumentApprovalController.updateApproval(
            null,
            'Approved',
            'Test comment'
        );
    } catch (AuraHandledException e) {
        errorReceived = true;
    }

    Test.stopTest();

    System.assertEquals(
        true,
        errorReceived,
        'An error should occur when Approval ID is missing.'
    );
}
}