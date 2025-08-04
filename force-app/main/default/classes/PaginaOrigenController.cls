public class PaginaOrigenController {
    public PageReference irAPaginaDestino() {
        PageReference destino = Page.paginaDestino;
        destino.getParameters().put('id', '001XXXXXXXXXXXX');
        return destino;
    }
}
