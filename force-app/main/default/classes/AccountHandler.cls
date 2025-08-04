public class AccountHandler {

    public static void beforeInsert(List<Account> newAccounts) {
        for (Account acc : newAccounts) {
            if (String.isBlank(acc.Name)) {
                acc.Name = 'Nombre por defecto';
            }
        }
    }

    public static void beforeUpdate(List<Account> newAccounts, Map<Id, Account> oldMap) {
        for (Account acc : newAccounts) {
            Account oldAcc = oldMap.get(acc.Id);
            if (oldAcc.Name != acc.Name) {
                System.debug('El nombre de la cuenta cambió de ' + oldAcc.Name + ' a ' + acc.Name);
            }
        }
    }

    public static void afterInsert(List<Account> newAccounts) {
        System.debug('Se insertaron ' + newAccounts.size() + ' cuentas.');
    }

    public static void afterUpdate(List<Account> newAccounts, Map<Id, Account> oldMap) {
        System.debug('Se actualizaron ' + newAccounts.size() + ' cuentas.');
    }

    public static void afterDelete(List<Account> oldAccounts) {
        System.debug('Se eliminaron ' + oldAccounts.size() + ' cuentas.');
    }
}
