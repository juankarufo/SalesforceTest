public class AccountControllerActionsExtension {
    
    private final Account acct;

    // Constructor: recibe el standard controller
    public AccountControllerActionsExtension(ApexPages.StandardController stdController) {
        this.acct = (Account)stdController.getRecord();
    }

    // Método para eliminar la cuenta
    public PageReference deleteAccount() {
        try {
            delete acct;
            // Redireccionamos a la lista de cuentas tras eliminar
            return new PageReference('/' + Schema.getGlobalDescribe().get('Account').getDescribe().getKeyPrefix() + '/o');
        } catch (Exception e) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Error al eliminar la cuenta: ' + e.getMessage()));
            return null;
        }
    }
}
