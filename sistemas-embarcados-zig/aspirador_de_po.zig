const std = @import("std");

const CAPACIDADE_RESERVATORIO: usize = 10;

// ==========================================
// ZONAS DO AMBIENTE
// ==========================================

const Zona = struct {
    sujeira: u8 = 0,
    obstaculo: bool = false,
};

// ==========================================
// COMANDOS DO ASPIRADOR
// ==========================================

const Comando = enum {
    ligar,
    desligar,
    limpar,
    esvaziar,
    limpar_filtro,
    recarregar,
    diagnosticar,
};

// ==========================================
// ASPIRADOR INTEGRADO
// ==========================================

const Aspirador = struct {
    // Energia
    ligado: bool = false,
    bateria: u8 = 100,

    // Motor e potencia
    motor_ligado: bool = false,
    potencia: u8 = 0,

    // Sistema de sucção
    sucao_ativa: bool = false,
    filtro_sujo: bool = false,

    // Reservatorio
    reservatorio: usize = 0,

    // Movimentacao
    distancia_percorrida: usize = 0,
    obstaculos_encontrados: usize = 0,

    // Estatisticas
    sujeira_coletada: usize = 0,
    operacoes: usize = 0,
    manutencoes: usize = 0,
    erros: usize = 0,
    custo_centavos: usize = 0,

    // ======================================
    // REGISTRO DE OPERACOES
    // ======================================

    fn registrar(
        self: *Aspirador,
        evento: []const u8,
    ) void {
        self.operacoes += 1;
        self.custo_centavos += 2;

        std.debug.print(
            "Operacao: {s}\n",
            .{evento},
        );
    }

    // ======================================
    // LIGAR ASPIRADOR
    // ======================================

    pub fn ligar(self: *Aspirador) void {
        if (self.bateria == 0) {
            self.erros += 1;

            std.debug.print(
                "Bateria descarregada.\n",
                .{},
            );

            return;
        }

        self.ligado = true;

        self.registrar("Ligar aspirador");

        std.debug.print(
            "Aspirador ligado!\n",
            .{},
        );
    }

    // ======================================
    // DESLIGAR ASPIRADOR
    // ======================================

    pub fn desligar(self: *Aspirador) void {
        self.ligado = false;
        self.motor_ligado = false;
        self.sucao_ativa = false;
        self.potencia = 0;

        self.registrar("Desligar aspirador");

        std.debug.print(
            "Aspirador desligado.\n",
            .{},
        );
    }

    // ======================================
    // CONTROLE DO MOTOR E DA SUCCAO
    // ======================================

    fn ativarMotor(self: *Aspirador) void {
        if (!self.ligado or self.bateria == 0) {
            self.motor_ligado = false;
            self.sucao_ativa = false;
            return;
        }

        self.motor_ligado = true;
        self.sucao_ativa = true;
        self.potencia = 80;

        self.registrar("Ativar motor e succao");
    }

    fn desativarMotor(self: *Aspirador) void {
        self.motor_ligado = false;
        self.sucao_ativa = false;
        self.potencia = 0;

        self.registrar("Desativar motor");
    }

    // ======================================
    // ASPIRAR PARTICULAS RECURSIVAMENTE
    // ======================================

    fn aspirarSujeira(
        self: *Aspirador,
        zona: *Zona,
    ) void {
        // Condicao de parada
        if (zona.sujeira == 0) return;

        // Verificar obstaculos
        if (zona.obstaculo) return;

        // Verificar energia
        if (!self.ligado or self.bateria == 0) {
            self.desativarMotor();

            self.erros += 1;

            return;
        }

        // Verificar reservatorio
        if (self.reservatorio >= CAPACIDADE_RESERVATORIO) {
            self.desativarMotor();

            std.debug.print(
                "Reservatorio cheio!\n",
                .{},
            );

            return;
        }

        // Verificar filtro
        if (self.filtro_sujo) {
            self.desativarMotor();

            std.debug.print(
                "Filtro precisa de limpeza.\n",
                .{},
            );

            return;
        }

        // Ativar sucao
        self.ativarMotor();

        // Coletar uma particula
        zona.sujeira -= 1;

        self.reservatorio += 1;
        self.sujeira_coletada += 1;

        // Consumir bateria
        self.bateria -= 1;

        // Atualizar custos
        self.custo_centavos += 1;

        // Continuar recursivamente
        self.aspirarSujeira(zona);
    }

    // ======================================
    // MOVIMENTACAO E NAVEGACAO
    // ======================================

    fn movimentar(
        self: *Aspirador,
        zona: *Zona,
    ) void {
        if (!self.ligado or self.bateria == 0) {
            return;
        }

        if (zona.obstaculo) {
            self.obstaculos_encontrados += 1;

            std.debug.print(
                "Obstaculo encontrado. Desviando.\n",
                .{},
            );

            self.registrar("Desviar de obstaculo");

            return;
        }

        self.distancia_percorrida += 1;

        // Consumo de energia da movimentacao
        if (self.bateria > 0) {
            self.bateria -= 1;
        }

        self.registrar("Movimentar aspirador");
    }

    // ======================================
    // LIMPEZA RECURSIVA DO AMBIENTE
    // ======================================

    fn limparAmbiente(
        self: *Aspirador,
        zonas: []Zona,
        indice: usize,
    ) void {
        // Finalizar quando todas as zonas forem verificadas
        if (indice >= zonas.len) return;

        // Verificar condicoes do aparelho
        if (!self.ligado or self.bateria == 0) {
            self.desativarMotor();
            return;
        }

        if (self.reservatorio >= CAPACIDADE_RESERVATORIO) {
            self.desativarMotor();
            return;
        }

        if (self.filtro_sujo) {
            self.desativarMotor();
            return;
        }

        std.debug.print(
            "\nLimpando zona {d}...\n",
            .{indice + 1},
        );

        // Navegar pelo ambiente
        self.movimentar(&zonas[indice]);

        // Aspirar a sujeira
        self.aspirarSujeira(&zonas[indice]);

        // Proxima zona por recursividade
        self.limparAmbiente(
            zonas,
            indice + 1,
        );
    }

    // ======================================
    // INICIAR LIMPEZA
    // ======================================

    pub fn limpar(
        self: *Aspirador,
        zonas: []Zona,
    ) void {
        if (!self.ligado) {
            self.ligar();
        }

        if (!self.ligado) return;

        std.debug.print(
            "\n=== INICIANDO LIMPEZA ===\n",
            .{},
        );

        self.registrar("Iniciar limpeza");

        self.limparAmbiente(zonas, 0);

        self.desativarMotor();

        std.debug.print(
            "\n=== LIMPEZA ENCERRADA ===\n",
            .{},
        );

        self.diagnosticar();
    }

    // ======================================
    // ESVAZIAR RESERVATORIO
    // ======================================

    pub fn esvaziarReservatorio(
        self: *Aspirador,
    ) void {
        self.reservatorio = 0;

        self.registrar("Esvaziar reservatorio");

        std.debug.print(
            "Reservatorio esvaziado.\n",
            .{},
        );

        self.diagnosticar();
    }

    // ======================================
    // LIMPAR FILTRO
    // ======================================

    pub fn limparFiltro(
        self: *Aspirador,
    ) void {
        self.filtro_sujo = false;
        self.manutencoes += 1;

        self.registrar("Limpar filtro");

        std.debug.print(
            "Filtro limpo.\n",
            .{},
        );

        self.diagnosticar();
    }

    // ======================================
    // RECARREGAR BATERIA
    // ======================================

    pub fn recarregar(
        self: *Aspirador,
    ) void {
        self.desligar();

        self.bateria = 100;

        self.registrar("Recarregar bateria");

        std.debug.print(
            "Bateria completamente carregada.\n",
            .{},
        );
    }

    // ======================================
    // DIAGNOSTICO GERAL
    // ======================================

    pub fn diagnosticar(
        self: *Aspirador,
    ) void {
        std.debug.print(
            "\n========== ASPIRADOR ==========\n" ++
            "Ligado: {}\n" ++
            "Bateria: {d}%\n" ++
            "Motor: {}\n" ++
            "Potencia: {d}%\n" ++
            "Succao ativa: {}\n" ++
            "Filtro sujo: {}\n" ++
            "Reservatorio: {d}/{d}\n" ++
            "Sujeira coletada: {d}\n" ++
            "Distancia percorrida: {d}\n" ++
            "Obstaculos encontrados: {d}\n" ++
            "Operacoes: {d}\n" ++
            "Manutencoes: {d}\n" ++
            "Erros: {d}\n" ++
            "Custo: {d} centavos\n" ++
            "================================\n",
            .{
                self.ligado,
                self.bateria,
                self.motor_ligado,
                self.potencia,
                self.sucao_ativa,
                self.filtro_sujo,
                self.reservatorio,
                CAPACIDADE_RESERVATORIO,
                self.sujeira_coletada,
                self.distancia_percorrida,
                self.obstaculos_encontrados,
                self.operacoes,
                self.manutencoes,
                self.erros,
                self.custo_centavos,
            },
        );
    }

    // ======================================
    // EXECUCAO RECURSIVA DE COMANDOS
    // ======================================

    pub fn executar(
        self: *Aspirador,
        comandos: []const Comando,
        zonas: []Zona,
        indice: usize,
    ) void {
        if (indice >= comandos.len) return;

        switch (comandos[indice]) {
            .ligar => self.ligar(),
            .desligar => self.desligar(),
            .limpar => self.limpar(zonas),
            .esvaziar => self.esvaziarReservatorio(),
            .limpar_filtro => self.limparFiltro(),
            .recarregar => self.recarregar(),
            .diagnosticar => self.diagnosticar(),
        }

        self.executar(
            comandos,
            zonas,
            indice + 1,
        );
    }
};

// ==========================================
// PROGRAMA PRINCIPAL
// ==========================================

pub fn main() void {
    var aspirador = Aspirador{};

    // Ambiente com diferentes quantidades de sujeira
    // e um obstaculo no caminho.

    var zonas = [_]Zona{
        .{ .sujeira = 3 },
        .{ .sujeira = 2 },
        .{ .sujeira = 4 },
        .{ .sujeira = 2, .obstaculo = true },
        .{ .sujeira = 3 },
        .{ .sujeira = 2 },
    };

    // Sequencia de operacoes
    const comandos = [_]Comando{
        .ligar,
        .limpar,
        .diagnosticar,
        .esvaziar,
        .limpar_filtro,
        .recarregar,
        .limpar,
        .desligar,
        .diagnosticar,
    };

    aspirador.executar(
        comandos[0..],
        zonas[0..],
        0,
    );
}