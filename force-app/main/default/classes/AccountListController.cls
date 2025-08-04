public class AccountListController {

    // Propiedad que devuelve la lista de cuentas
    public List<Account> getAccounts() {
        // Consulta simple para obtener las cuentas
        return [SELECT Id, Name, Phone, Industry FROM Account LIMIT 10];
    }

}
