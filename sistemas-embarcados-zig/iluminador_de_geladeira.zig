const std = @import("std");

// ==========================================
// COMANDOS DA GELADEIRA
// ==========================================

const Comando = enum {
    abrir_porta,
    fechar_porta,
    simular_falha,
    trocar_lampada,
    diagnosticar,
};

// ==========================================
// SISTEMA INTEGRADO DE ILUMINACAO
// ==========================================

const Geladeira = struct {
    // Controle da porta
    porta_aberta: bool = false,
    sensor_acionado: bool = false,

    // Controle da iluminacao
    lampada_ligada: bool = false,
    lampada_funcional: bool = true,

    // Informacoes operacionais
    acionamentos_lampada: usize = 0,
    aberturas_porta: usize = 0,
    manutencoes: usize = 0,
    erros: usize = 0,

    // Informacoes gerais da geladeira
    temperatura: i8 = 4,
    ligada: bool = true,

    // Registrar operacoes e atualizar indicadores
    fn registrar(self: *Geladeira, evento: []const u8) void {
        std.debug.print(
            "\nEvento registrado: {s}\n",
            .{evento},
        );
    }

    // Abrir porta e acionar a iluminacao
    pub fn abrirPorta(self: *Geladeira) void {
        if (!self.ligada) {
            std.debug.print("Geladeira desligada.\n", .{});
            return;
        }

        if (self.porta_aberta) {
            std.debug.print("A porta ja esta aberta.\n", .{});
            return;
        }

        self.porta_aberta = true;
        self.sensor_acionado = true;
        self.aberturas_porta += 1;

        if (self.lampada_funcional) {
            self.lampada_ligada = true;
            self.acionamentos_lampada += 1;

            std.debug.print(
                "Porta aberta: iluminacao ligada!\n",
                .{},
            );
        } else {
            self.lampada_ligada = false;
            self.erros += 1;

            std.debug.print(
                "Porta aberta, mas a lampada esta queimada.\n",
                .{},
            );
        }

        self.registrar("Abertura da porta");
        self.diagnosticar();
    }

    // Fechar porta e desligar a iluminacao
    pub fn fecharPorta(self: *Geladeira) void {
        if (!self.porta_aberta) {
            std.debug.print("A porta ja esta fechada.\n", .{});
            return;
        }

        self.porta_aberta = false;
        self.sensor_acionado = false;
        self.lampada_ligada = false;

        std.debug.print(
            "Porta fechada: iluminacao desligada!\n",
            .{},
        );

        self.registrar("Fechamento da porta");
        self.diagnosticar();
    }

    // Simular defeito na lampada
    pub fn simularFalha(self: *Geladeira) void {
        self.lampada_funcional = false;
        self.lampada_ligada = false;
        self.erros += 1;

        self.registrar("Falha na lampada");

        std.debug.print(
            "Falha detectada na iluminacao.\n",
            .{},
        );

        self.diagnosticar();
    }

    // Substituir lampada
    pub fn trocarLampada(self: *Geladeira) void {
        self.lampada_funcional = true;
        self.manutencoes += 1;

        if (self.porta_aberta and self.sensor_acionado) {
            self.lampada_ligada = true;
        }

        self.registrar("Substituicao da lampada");

        std.debug.print(
            "Lampada substituida com sucesso.\n",
            .{},
        );

        self.diagnosticar();
    }

    // Ajustar temperatura da geladeira
    pub fn ajustarTemperatura(
        self: *Geladeira,
        nova_temperatura: i8,
    ) void {
        self.temperatura = nova_temperatura;

        self.registrar("Ajuste de temperatura");

        std.debug.print(
            "Temperatura ajustada para {d} graus.\n",
            .{self.temperatura},
        );
    }

    // Diagnostico geral
    pub fn diagnosticar(self: *Geladeira) void {
        std.debug.print(
            "\n========== GELADEIRA ==========\n" ++
            "Ligada: {}\n" ++
            "Porta aberta: {}\n" ++
            "Sensor acionado: {}\n" ++
            "Lampada funcional: {}\n" ++
            "Lampada ligada: {}\n" ++
            "Temperatura: {d} C\n" ++
            "Aberturas: {d}\n" ++
            "Acionamentos da lampada: {d}\n" ++
            "Manutencoes: {d}\n" ++
            "Erros: {d}\n" ++
            "================================\n",
            .{
                self.ligada,
                self.porta_aberta,
                self.sensor_acionado,
                self.lampada_funcional,
                self.lampada_ligada,
                self.temperatura,
                self.aberturas_porta,
                self.acionamentos_lampada,
                self.manutencoes,
                self.erros,
            },
        );
    }

    // Executar comandos utilizando recursividade
    pub fn executar(
        self: *Geladeira,
        comandos: []const Comando,
        indice: usize,
    ) void {
        if (indice >= comandos.len) return;

        switch (comandos[indice]) {
            .abrir_porta => self.abrirPorta(),
            .fechar_porta => self.fecharPorta(),
            .simular_falha => self.simularFalha(),
            .trocar_lampada => self.trocarLampada(),
            .diagnosticar => self.diagnosticar(),
        }

        self.executar(comandos, indice + 1);
    }
};

// ==========================================
// PROGRAMA PRINCIPAL
// ==========================================

pub fn main() void {
    var geladeira = Geladeira{};

    const comandos = [_]Comando{
        .abrir_porta,
        .fechar_porta,
        .abrir_porta,
        .simular_falha,
        .fechar_porta,
        .abrir_porta,
        .trocar_lampada,
        .fechar_porta,
        .diagnosticar,
    };

    geladeira.executar(comandos[0..], 0);
}