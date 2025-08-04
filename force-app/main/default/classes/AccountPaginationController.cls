public class AccountPaginationController {
    public ApexPages.StandardSetController setCon { get; set; }

    public AccountPaginationController() {
        // Consulta con límite grande (el paginado lo maneja StandardSetController)
        List<Account> accounts = [SELECT Id, Name, Industry FROM Account ORDER BY Name];
        
        // Instanciar el StandardSetController
        setCon = new ApexPages.StandardSetController(accounts);
        setCon.setPageSize(5); // Número de registros por página
    }

    public List<Account> getAccounts() {
        return (List<Account>) setCon.getRecords();
    }

    public void next() {
        setCon.next();
    }

    public void previous() {
        setCon.previous();
    }

    public Boolean getHasNext() {
        return setCon.getHasNext();
    }

    public Boolean getHasPrevious() {
        return setCon.getHasPrevious();
    }
}
