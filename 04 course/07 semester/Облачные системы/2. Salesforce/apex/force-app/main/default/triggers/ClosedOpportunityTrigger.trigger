trigger ClosedOpportunityTrigger on Opportunity (after insert, after update) {
    List<Task> followUpTasks = new List<Task>();

    for (Opportunity opportunity : Trigger.new) {
        if (opportunity.StageName == 'Closed Won') {
            followUpTasks.add(new Task(
                Subject = 'Follow Up Test Task',
                WhatId = opportunity.Id
            ));
        }
    }

    if (!followUpTasks.isEmpty()) {
        insert followUpTasks;
    }
}