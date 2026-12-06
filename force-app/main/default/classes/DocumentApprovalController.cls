public with sharing class DocumentApprovalController {

    @AuraEnabled
    public static void updateApproval(
        Id approvalId,
        String decision,
        String comments
    ) {
        if (approvalId == null) {
            throw new AuraHandledException(
                'Approval ID is required.'
            );
        }

        if (decision != 'Approved' && decision != 'Rejected') {
            throw new AuraHandledException(
                'Decision must be Approved or Rejected.'
            );
        }

        Document_Approval__c approval = [
            SELECT Id, Approval_Status__c,
                   Decision_Date__c, Approver_Comments__c
            FROM Document_Approval__c
            WHERE Id = :approvalId
            LIMIT 1
        ];

        approval.Approval_Status__c = decision;
        approval.Decision_Date__c = System.now();
        approval.Approver_Comments__c = comments;

        update approval;
    }
}