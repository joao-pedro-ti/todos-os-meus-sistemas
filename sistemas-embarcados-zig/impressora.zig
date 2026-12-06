const std = @import("std");

const Impressora = struct {
    ligada: bool = false,
    rede_conectada: bool = false,
    papel: usize = 20,
    tinta: usize = 500,
    paginas: usize = 0,
    custo_centavos: usize = 0,
    operacoes: usize = 0,
    erros: usize = 0,

    // Registrar operacoes e custos
    fn registrar(self: *Impressora, nome: []const u8) void {
        self.operacoes += 1;
        self.custo_centavos += 1;

        std.debug.print("Operacao: {s}\n", .{nome});
    }

    // Ligar impressora
    pub fn ligar(self: *Impressora) void {
        self.ligada = true;

        self.registrar("Ligar impressora");
        self.diagnosticar();
    }

    // Conectar a rede
    pub fn conectarRede(self: *Impressora) void {
        self.rede_conectada = true;

        self.registrar("Conectar rede");
        self.diagnosticar();
    }

    // Alimentar papel
    fn alimentarPapel(self: *Impressora) bool {
        if (self.papel == 0) {
            self.erros += 1;

            std.debug.print("Sem papel.\n", .{});

            self.diagnosticar();
            return false;
        }

        self.papel -= 1;

        self.registrar("Alimentar papel");
        self.diagnosticar();

        return true;
    }

    // Formatar documento
    fn formatarDocumento(self: *Impressora) void {
        std.debug.print("\n========== IMPRESSAO ==========\n", .{});

        self.registrar("Formatar documento");
    }

    // Imprimir caracteres recursivamente
    fn imprimirCaracteres(
        self: *Impressora,
        documento: []const u8,
        indice: usize,
    ) bool {
        if (indice >= documento.len) return true;

        if (self.tinta == 0) {
            self.erros += 1;

            std.debug.print(
                "\nImpressao interrompida: tinta esgotada.\n",
                .{},
            );

            return false;
        }

        std.debug.print("{c}", .{documento[indice]});

        self.tinta -= 1;

        return self.imprimirCaracteres(
            documento,
            indice + 1,
        );
    }

    // Finalizar impressao e calcular custos
    fn finalizarImpressao(self: *Impressora) void {
        self.paginas += 1;
        self.custo_centavos += 25;

        self.registrar("Finalizar impressao");
        self.diagnosticar();
    }

    // Imprimir documento
    pub fn imprimir(
        self: *Impressora,
        documento: []const u8,
    ) void {
        if (!self.ligada) {
            self.ligar();
        }

        if (documento.len == 0) {
            self.erros += 1;
            std.debug.print("Documento vazio.\n", .{});
            self.diagnosticar();
            return;
        }

        if (!self.alimentarPapel()) return;

        self.formatarDocumento();

        const sucesso = self.imprimirCaracteres(
            documento,
            0,
        );

        std.debug.print("\n================================\n", .{});

        if (!sucesso) {
            self.diagnosticar();
            return;
        }

        self.finalizarImpressao();

        std.debug.print("Impressao concluida.\n", .{});
    }

    // Limpar cabecote de impressao
    pub fn limparCabecote(self: *Impressora) void {
        if (self.tinta > 0) {
            self.tinta -= 1;
        }

        if (self.erros > 0) {
            self.erros -= 1;
        }

        self.registrar("Limpar cabecote");
        self.diagnosticar();
    }

    // Diagnosticar impressora
    pub fn diagnosticar(self: *Impressora) void {
        std.debug.print(
            "\n=== DIAGNOSTICO DA IMPRESSORA ===\n" ++
            "Ligada: {}\n" ++
            "Rede conectada: {}\n" ++
            "Papel restante: {d}\n" ++
            "Tinta restante: {d}\n" ++
            "Paginas impressas: {d}\n" ++
            "Operacoes: {d}\n" ++
            "Erros: {d}\n" ++
            "Custo: {d} centavos\n",
            .{
                self.ligada,
                self.rede_conectada,
                self.papel,
                self.tinta,
                self.paginas,
                self.operacoes,
                self.erros,
                self.custo_centavos,
            },
        );
    }
};

pub fn main() void {
    var impressora = Impressora{};

    impressora.ligar();
    impressora.conectarRede();

    impressora.imprimir(
        "Ola! Este documento foi criado em Zig.",
    );

    impressora.imprimir(
        "Segunda impressao de teste.",
    );

    impressora.limparCabecote();
    impressora.diagnosticar();
}