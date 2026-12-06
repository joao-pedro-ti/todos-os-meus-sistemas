const std = @import("std");

// ==========================================
// CONFIGURACAO DO APARELHO
// ==========================================

const Perfil = enum {
    android_generico,
    samsung_galaxy,
    pixel_6_ou_mais_novo,
    pixel_anterior,
    iphone_face_id,
};

// ==========================================
// EVENTOS DOS BOTOES
// ==========================================

const Evento = struct {
    power: bool = false,
    volume_up: bool = false,
    volume_down: bool = false,
    duracao_ms: u32 = 100,
};

// ==========================================
// SISTEMA INTEGRADO DO CELULAR
// ==========================================

const Celular = struct {
    // Configuracao
    perfil: Perfil = .android_generico,

    // Energia
    ligado: bool = true,
    bateria: u8 = 80,

    // Tela
    tela_acesa: bool = true,
    bloqueado: bool = false,

    // Botoes e multimidia
    volume: u8 = 50,
    capturas: usize = 0,

    // Menu e funcionalidades
    menu_energia: bool = false,
    menu_desligamento_sos: bool = false,
    assistente_acionado: bool = false,

    // Inicializacao
    fastboot: bool = false,
    recovery: bool = false,

    // Contabilizacao
    reinicios: usize = 0,
    eventos: usize = 0,
    ultima_acao: []const u8 = "Inicializacao",

    // Controle da sequencia de reinicializacao iOS
    etapa_reinicio_ios: u8 = 0,

    // ======================================
    // REGISTRO E DIAGNOSTICO
    // ======================================

    fn registrar(self: *Celular, acao: []const u8) void {
        self.ultima_acao = acao;
        self.eventos += 1;

        std.debug.print("Acao: {s}\n", .{acao});
    }

    pub fn diagnosticar(self: *Celular) void {
        const estado = if (self.fastboot)
            "FASTBOOT"
        else if (self.recovery)
            "RECOVERY"
        else if (!self.ligado)
            "DESLIGADO"
        else
            "NORMAL";

        std.debug.print(
            "\n========== CELULAR ==========\n" ++
            "Perfil: {s}\n" ++
            "Estado: {s}\n" ++
            "Tela acesa: {}\n" ++
            "Bloqueado: {}\n" ++
            "Bateria: {d}%\n" ++
            "Volume: {d}%\n" ++
            "Capturas: {d}\n" ++
            "Reinicios: {d}\n" ++
            "Menu de energia: {}\n" ++
            "Menu de desligamento/SOS: {}\n" ++
            "Eventos: {d}\n" ++
            "Ultima acao: {s}\n" ++
            "=============================\n",
            .{
                @tagName(self.perfil),
                estado,
                self.tela_acesa,
                self.bloqueado,
                self.bateria,
                self.volume,
                self.capturas,
                self.reinicios,
                self.menu_energia,
                self.menu_desligamento_sos,
                self.eventos,
                self.ultima_acao,
            },
        );
    }

    // ======================================
    // ENERGIA E TELA
    // ======================================

    fn ligarCelular(self: *Celular) void {
        self.ligado = true;
        self.tela_acesa = true;
        self.bloqueado = true;

        self.fastboot = false;
        self.recovery = false;

        self.registrar("Celular ligado");
    }

    fn desligarCelular(self: *Celular) void {
        self.ligado = false;
        self.tela_acesa = false;
        self.bloqueado = true;

        self.menu_energia = false;
        self.menu_desligamento_sos = false;

        self.registrar("Celular desligado");
    }

    fn alternarTela(self: *Celular) void {
        if (!self.ligado) return;

        self.tela_acesa = !self.tela_acesa;

        if (!self.tela_acesa) {
            self.bloqueado = true;
            self.registrar("Tela bloqueada");
        } else {
            self.registrar("Tela ativada");
        }
    }

    fn reiniciarCelular(self: *Celular) void {
        self.reinicios += 1;

        self.ligado = true;
        self.tela_acesa = true;
        self.bloqueado = true;

        self.menu_energia = false;
        self.menu_desligamento_sos = false;
        self.assistente_acionado = false;

        self.fastboot = false;
        self.recovery = false;

        self.etapa_reinicio_ios = 0;

        self.registrar("Celular reiniciado");
    }

    // ======================================
    // MULTIMIDIA E CAPTURA DE TELA
    // ======================================

    fn aumentarVolume(self: *Celular) void {
        self.volume = if (self.volume >= 95)
            100
        else
            self.volume + 5;

        self.registrar("Volume aumentado");
    }

    fn diminuirVolume(self: *Celular) void {
        self.volume = if (self.volume <= 5)
            0
        else
            self.volume - 5;

        self.registrar("Volume diminuido");
    }

    fn capturarTela(self: *Celular) void {
        if (!self.ligado) return;

        self.capturas += 1;

        self.registrar("Captura de tela realizada");
    }

    // ======================================
    // INICIALIZACAO E MODOS ESPECIAIS
    // ======================================

    fn entrarFastboot(self: *Celular) void {
        self.ligado = false;
        self.tela_acesa = true;
        self.fastboot = true;
        self.recovery = false;

        self.registrar("Modo Fastboot iniciado");
    }

    // ======================================
    // ANDROID
    // ======================================

    fn processarAndroid(
        self: *Celular,
        evento: Evento,
    ) void {
        const power_down =
            evento.power and
            evento.volume_down and
            !evento.volume_up;

        const power_up =
            evento.power and
            evento.volume_up and
            !evento.volume_down;

        const somente_power =
            evento.power and
            !evento.volume_up and
            !evento.volume_down;

        // Aparelho desligado
        if (!self.ligado and !self.fastboot) {

            // Pixel 6 ou posterior:
            // Power + Volume Down = Fastboot
            if (
                self.perfil == .pixel_6_ou_mais_novo and
                power_down and
                evento.duracao_ms >= 1000
            ) {
                self.entrarFastboot();
                return;
            }

            // Pixel anterior:
            // Power + Volume Up = Fastboot
            if (
                self.perfil == .pixel_anterior and
                power_up and
                evento.duracao_ms >= 1000
            ) {
                self.entrarFastboot();
                return;
            }

            // Power pressionado para ligar
            if (
                somente_power and
                evento.duracao_ms >= 1000
            ) {
                self.ligarCelular();
                return;
            }

            self.registrar("Combinacao sem acao configurada");
            return;
        }

        // Navegacao simplificada do menu Fastboot
        if (self.fastboot) {
            if (evento.volume_down and !evento.power) {
                self.registrar("Navegacao Fastboot: proxima opcao");
                return;
            }

            if (evento.volume_up and !evento.power) {
                self.registrar("Navegacao Fastboot: opcao anterior");
                return;
            }

            if (somente_power) {
                self.recovery = true;
                self.fastboot = false;

                self.registrar("Selecao de Recovery Mode");
                return;
            }

            return;
        }

        // Power + Volume Down: captura de tela
        if (
            power_down and
            evento.duracao_ms <= 500
        ) {
            self.capturarTela();
            return;
        }

        // Samsung: Power + Volume Down prolongados
        // Reinicializacao forcada simulada
        if (
            self.perfil == .samsung_galaxy and
            power_down and
            evento.duracao_ms >= 5000
        ) {
            self.reiniciarCelular();
            return;
        }

        // Power sozinho
        if (somente_power) {
            if (evento.duracao_ms <= 500) {
                self.alternarTela();
            } else {
                self.menu_energia = true;
                self.registrar("Menu de energia aberto");
            }

            return;
        }

        // Volume sozinho
        if (
            !evento.power and
            evento.volume_up and
            !evento.volume_down
        ) {
            self.aumentarVolume();
            return;
        }

        if (
            !evento.power and
            evento.volume_down and
            !evento.volume_up
        ) {
            self.diminuirVolume();
            return;
        }

        self.registrar("Combinacao Android nao configurada");
    }

    // ======================================
    // IPHONE COM FACE ID
    // ======================================

    fn processarIphone(
        self: *Celular,
        evento: Evento,
    ) void {
        const somente_power =
            evento.power and
            !evento.volume_up and
            !evento.volume_down;

        const somente_volume_up =
            !evento.power and
            evento.volume_up and
            !evento.volume_down;

        const somente_volume_down =
            !evento.power and
            evento.volume_down and
            !evento.volume_up;

        // Sequencia de reinicializacao forcada:
        // Volume Up -> Volume Down -> Power

        if (
            self.etapa_reinicio_ios == 1 and
            somente_volume_down and
            evento.duracao_ms <= 500
        ) {
            self.etapa_reinicio_ios = 2;
            self.registrar("Reinicio iPhone: etapa 2");
            return;
        }

        if (
            self.etapa_reinicio_ios == 2 and
            somente_power and
            evento.duracao_ms >= 1000
        ) {
            self.reiniciarCelular();
            return;
        }

        // Reinicio interrompido por outra sequencia
        if (self.etapa_reinicio_ios != 0) {
            self.etapa_reinicio_ios = 0;
        }

        if (!self.ligado) {
            if (
                somente_power and
                evento.duracao_ms >= 1000
            ) {
                self.ligarCelular();
                return;
            }

            self.registrar("Aparelho desligado");
            return;
        }

        // Primeira etapa do reinicio forcado
        if (
            somente_volume_up and
            evento.duracao_ms <= 500
        ) {
            self.etapa_reinicio_ios = 1;
            self.registrar("Reinicio iPhone: etapa 1");
            return;
        }

        // Power + Volume Up: captura de tela
        if (
            evento.power and
            evento.volume_up and
            !evento.volume_down and
            evento.duracao_ms <= 500
        ) {
            self.capturarTela();
            return;
        }

        // Power + qualquer Volume:
        // Exibir controles de desligamento e SOS
        if (
            evento.power and
            (evento.volume_up or evento.volume_down) and
            evento.duracao_ms >= 1000
        ) {
            self.menu_desligamento_sos = true;

            self.registrar(
                "Menu de desligamento e SOS exibido",
            );
            return;
        }

        // Power sozinho
        if (somente_power) {
            if (evento.duracao_ms <= 500) {
                self.alternarTela();
            } else {
                self.assistente_acionado = true;
                self.registrar("Assistente acionado");
            }

            return;
        }

        // Volume sozinho
        if (somente_volume_up) {
            self.aumentarVolume();
            return;
        }

        if (somente_volume_down) {
            self.diminuirVolume();
            return;
        }

        self.registrar("Combinacao iPhone nao configurada");
    }

    // ======================================
    // CONTROLADOR GERAL DOS BOTOES
    // ======================================

    pub fn processar(
        self: *Celular,
        evento: Evento,
    ) void {
        if (self.perfil == .iphone_face_id) {
            self.processarIphone(evento);
        } else {
            self.processarAndroid(evento);
        }

        self.diagnosticar();
    }

    // ======================================
    // EXECUCAO RECURSIVA
    // ======================================

    pub fn executarEventos(
        self: *Celular,
        lista: []const Evento,
        indice: usize,
    ) void {
        if (indice >= lista.len) return;

        self.processar(lista[indice]);

        self.executarEventos(
            lista,
            indice + 1,
        );
    }
};

// ==========================================
// PROGRAMA PRINCIPAL
// ==========================================

pub fn main() void {

    // SAMSUNG GALAXY
    std.debug.print("\n=== SAMSUNG GALAXY ===\n", .{});

    var samsung = Celular{
        .perfil = .samsung_galaxy,
    };

    const eventos_samsung = [_]Evento{
        .{ .power = true, .duracao_ms = 150 },
        .{ .power = true, .duracao_ms = 150 },
        .{ .power = true, .volume_down = true, .duracao_ms = 150 },
        .{ .volume_up = true },
        .{ .power = true, .duracao_ms = 1500 },
        .{ .power = true, .volume_down = true, .duracao_ms = 6000 },
    };

    samsung.executarEventos(eventos_samsung[0..], 0);

    // GOOGLE PIXEL 6 OU POSTERIOR
    std.debug.print("\n=== GOOGLE PIXEL ===\n", .{});

    var pixel = Celular{
        .perfil = .pixel_6_ou_mais_novo,
        .ligado = false,
        .tela_acesa = false,
    };

    const eventos_pixel = [_]Evento{
        .{
            .power = true,
            .volume_down = true,
            .duracao_ms = 10000,
        },
    };

    pixel.executarEventos(eventos_pixel[0..], 0);

    // IPHONE COM FACE ID
    std.debug.print("\n=== IPHONE ===\n", .{});

    var iphone = Celular{
        .perfil = .iphone_face_id,
    };

    const eventos_iphone = [_]Evento{
        .{ .volume_up = true, .duracao_ms = 150 },
        .{ .volume_down = true, .duracao_ms = 150 },
        .{ .power = true, .duracao_ms = 3000 },
        .{ .power = true, .volume_up = true, .duracao_ms = 150 },
        .{ .power = true, .volume_down = true, .duracao_ms = 2000 },
    };

    iphone.executarEventos(eventos_iphone[0..], 0);
}