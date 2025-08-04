trigger AccountTrigger on Account (
    before insert, before update, 
    after insert, after update, after delete
) {
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            AccountHandler.beforeInsert(Trigger.new);
        }
        if (Trigger.isUpdate) {
            AccountHandler.beforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            AccountHandler.afterInsert(Trigger.new);
        }
        if (Trigger.isUpdate) {
            AccountHandler.afterUpdate(Trigger.new, Trigger.oldMap);
        }
        if (Trigger.isDelete) {
            AccountHandler.afterDelete(Trigger.old);
        }
    }
}
