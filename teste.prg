
PROCEDURE Main()

    LOCAL oInvoice
    LOCAL cXML := '<?xml version="1.0" encoding="UTF-8"?>' + ;
        '<Invoice xmlns="urn:oasis:names:specification:ubl:schema:xsd:Invoice-2"' + ;
        ' xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"' + ;
        ' xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2">' + ;
        ' <cbc:UBLVersionID>2.1</cbc:UBLVersionID>' + ;
        ' <cbc:ID>FAT-2026-0001</cbc:ID>' + ;
        ' <cbc:IssueDate>2026-08-04</cbc:IssueDate>' + ;
        ' <cbc:InvoiceTypeCode>380</cbc:InvoiceTypeCode>' + ;
        ' <cbc:DocumentCurrencyCode>BRL</cbc:DocumentCurrencyCode>' + ;
        ' <cac:AccountingSupplierParty>' + ;
        '   <cac:Party>' + ;
        '     <cac:PartyName>' + ;
        '       <cbc:Name>Empresa Fornecedora LTDA</cbc:Name>' + ;
        '     </cac:PartyName>' + ;
        '   </cac:Party>' + ;
        ' </cac:AccountingSupplierParty>' + ;
        ' <cac:AccountingCustomerParty>' + ;
        '   <cac:Party>' + ;
        '     <cac:PartyName>' + ;
        '       <cbc:Name>Cliente Comprador S/A</cbc:Name>' + ;
        '     </cac:PartyName>' + ;
        '   </cac:Party>' + ;
        ' </cac:AccountingCustomerParty>' + ;
        ' <cac:LegalMonetaryTotal>' + ;
        '   <cbc:LineExtensionAmount currencyID="BRL">150.00</cbc:LineExtensionAmount>' + ;
        '   <cbc:TaxExclusiveAmount currencyID="BRL">150.00</cbc:TaxExclusiveAmount>' + ;
        '   <cbc:TaxInclusiveAmount currencyID="BRL">150.00</cbc:TaxInclusiveAmount>' + ;
        '   <cbc:PayableAmount currencyID="BRL">150.00</cbc:PayableAmount>' + ;
        ' </cac:LegalMonetaryTotal>' + ;
        ' <cac:InvoiceLine>' + ;
        '   <cbc:ID>1</cbc:ID>' + ;
        '   <cbc:InvoicedQuantity unitCode="C62">1.0</cbc:InvoicedQuantity>' + ;
        '   <cbc:LineExtensionAmount currencyID="BRL">150.00</cbc:LineExtensionAmount>' + ;
        '   <cac:Item>' + ;
        '     <cbc:Description>Licença de Software Anual</cbc:Description>' + ;
        '     <cbc:Name>Assinatura</cbc:Name>' + ;
        '   </cac:Item>' + ;
        '   <cac:Price>' + ;
        '     <cbc:PriceAmount currencyID="BRL">150.00</cbc:PriceAmount>' + ;
        '   </cac:Price>' + ;
        ' </cac:InvoiceLine>' + ;
        '</Invoice>'

    // Limpa tela
    CLEAR SCREEN
    
    // Cria a tabela se não existir
    CriaTabelaFatura()
    ?
    
    // Exemplo 1: Criar objeto a partir de uma string XML
    ? "Exemplo 1: Criando objeto a partir de uma string XML"
    ? Replicate("-", 50)
    
    oInvoice := TUBLInvoice():New(cXML)
    
    IF oInvoice:lLoaded
        ? "XML carregado com sucesso!"
        oInvoice:Report()
        
        // Salva no DBF
        IF oInvoice:SaveToDBF()
            ? "Fatura salva no DBF com sucesso!"
        ELSE
            ? "Erro ao salvar no DBF:", oInvoice:GetError()
        ENDIF
        
        // Exporta para arquivo
        oInvoice:ExportToFile("FATURA_SAIDA.xml")
    ELSE
        ? "Erro ao carregar XML:", oInvoice:GetError()
    ENDIF
    
    ? 
    WAIT "Pressione uma tecla para continuar..."
    
    // Exemplo 2: Carregar de arquivo
    ? "Exemplo 2: Carregando de um arquivo XML"
    ? Replicate("-", 50)
    
    // Cria um arquivo de exemplo
    MemoWrit("FATURA_EXEMPLO.xml", cXML)
    
    oInvoice := TUBLInvoice():New()
    oInvoice:Load("FATURA_EXEMPLO.xml")
    
    IF oInvoice:lLoaded
        ? "Arquivo carregado com sucesso!"
        ? "ID:", oInvoice:GetInvoiceID()
        ? "Data:", oInvoice:GetIssueDate()
        ? "Fornecedor:", oInvoice:GetSupplierName()
        ? "Cliente:", oInvoice:GetCustomerName()
        ? "Total:", oInvoice:GetTotalAmount()
        oInvoice:Summary()
    ENDIF
    
    ? 
    WAIT "Pressione uma tecla para continuar..."
    
    // Exemplo 3: Listar faturas do DBF
    ? "Exemplo 3: Listando faturas do DBF"
    ? Replicate("-", 50)
    
    IF File("FATURAS.DBF")
        USE FATURAS NEW
        
        ? "Faturas armazenadas:"
        ? Replicate("-", 70)
        ? "ID", "Número", "Emissão", "Fornecedor", "Total"
        ? Replicate("-", 70)
        
        DO WHILE !Eof()
            ? ID, NUMERO, DTOC(EMISSAO), Left(FORNECEDOR, 15), TOTAL_PAGAR
            SKIP
        ENDDO
        
        CLOSE
    ENDIF
    
    ? 
    WAIT "Pressione uma tecla para sair..."

RETURN

// Inclui as funções auxiliares
#include "TUBLInvoice.class"

// Função para criar a tabela DBF (se não existir no programa principal)
PROCEDURE CriaTabelaFatura()

    LOCAL cArquivo := "FATURAS.DBF"
    LOCAL aStruct := {;
        {"ID", "C", 20, 0},;
        {"NUMERO", "C", 15, 0},;
        {"EMISSAO", "D", 8, 0},;
        {"TIPO", "C", 3, 0},;
        {"MOEDA", "C", 3, 0},;
        {"FORNECEDOR", "C", 100, 0},;
        {"CLIENTE", "C", 100, 0},;
        {"TOTAL_BRUTO", "N", 15, 2},;
        {"TOTAL_LIQUIDO", "N", 15, 2},;
        {"TOTAL_PAGAR", "N", 15, 2},;
        {"XML", "M", 10, 0},;
        {"STATUS", "C", 1, 0},;
        {"DT_IMPORT", "D", 8, 0},;
        {"IMPORTADO", "L", 1, 0} ;
    }

    IF !File(cArquivo)
        DbCreate(cArquivo, aStruct)
        ? "Tabela FATURAS.DBF criada com sucesso!"
    ENDIF

RETURN



