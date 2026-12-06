const std = @import("std");

const Comando = enum {
    andar,
    correr,
    parar,
    pegar,
    soltar,
    diagnosticar,
};

const Robo = struct {
    ligado: bool = false,
    motor_esquerdo: u8 = 0,
    motor_direito: u8 = 0,
    garra_fechada: bool = false,
    objetos: usize = 0,
    bateria: u8 = 100,
    distancia: usize = 0,
    custo_centavos: usize = 0,
    operacoes: usize = 0,

    // Ligar e registrar a operacao
    pub fn ligar(self: *Robo) void {
        if (!self.ligado) {
            self.ligado = true;
            self.registrar("Ligar");
        }
    }

    // Registrar custos e operacoes
    fn registrar(self: *Robo, nome: []const u8) void {
        if (self.bateria > 0) {
            self.bateria -= 1;
        }

        self.custo_centavos += 5;
        self.operacoes += 1;

        std.debug.print("Operacao: {s}\n", .{nome});
    }

    // Diagnosticar todos os componentes
    fn diagnosticar(self: *Robo) void {
        std.debug.print(
            "\n=== DIAGNOSTICO DO ROBO ===\n" ++
            "Ligado: {}\n" ++
            "Motor esquerdo: {d}%\n" ++
            "Motor direito: {d}%\n" ++
            "Garra: {s}\n" ++
            "Objetos: {d}\n" ++
            "Bateria: {d}%\n" ++
            "Distancia: {d}\n" ++
            "Operacoes: {d}\n" ++
            "Custo: {d} centavos\n",
            .{
                self.ligado,
                self.motor_esquerdo,
                self.motor_direito,
                if (self.garra_fechada) "Fechada" else "Aberta",
                self.objetos,
                self.bateria,
                self.distancia,
                self.operacoes,
                self.custo_centavos,
            },
        );
    }

    // Controlar motores e energia
    fn definirMotores(self: *Robo, velocidade: u8) void {
        if (self.bateria == 0) {
            self.motor_esquerdo = 0;
            self.motor_direito = 0;
            std.debug.print("Bateria esgotada.\n", .{});
            return;
        }

        self.ligar();

        if (self.bateria == 0) return;

        self.motor_esquerdo = velocidade;
        self.motor_direito = velocidade;

        self.registrar("Controle dos motores");
        self.diagnosticar();
    }

    // Andar
    pub fn andar(self: *Robo) void {
        self.definirMotores(35);

        if (self.motor_esquerdo > 0) {
            self.distancia += 1;
        }

        self.registrar("Andar");
        self.diagnosticar();
    }

    // Correr
    pub fn correr(self: *Robo) void {
        self.definirMotores(85);

        if (self.motor_esquerdo > 0) {
            self.distancia += 2;
        }

        self.registrar("Correr");
        self.diagnosticar();
    }

    // Parar
    pub fn parar(self: *Robo) void {
        self.motor_esquerdo = 0;
        self.motor_direito = 0;

        self.registrar("Parar");
        self.diagnosticar();
    }

    // Pegar objetos
    pub fn pegarObjeto(self: *Robo) void {
        self.parar();

        if (self.bateria == 0) return;

        self.ligar();
        self.garra_fechada = true;
        self.objetos += 1;

        self.registrar("Pegar objeto");
        self.diagnosticar();
    }

    // Soltar objetos
    pub fn soltarObjeto(self: *Robo) void {
        self.parar();

        if (self.bateria == 0) return;

        if (self.garra_fechada and self.objetos > 0) {
            self.objetos -= 1;
        }

        self.garra_fechada = false;

        self.registrar("Soltar objeto");
        self.diagnosticar();
    }

    // Executar comandos recursivamente
    pub fn executar(
        self: *Robo,
        comandos: []const Comando,
        indice: usize,
    ) void {
        if (indice >= comandos.len) return;

        switch (comandos[indice]) {
            .andar => self.andar(),
            .correr => self.correr(),
            .parar => self.parar(),
            .pegar => self.pegarObjeto(),
            .soltar => self.soltarObjeto(),
            .diagnosticar => self.diagnosticar(),
        }

        self.executar(comandos, indice + 1);
    }
};

pub fn main() void {
    var robo = Robo{};

    const comandos = [_]Comando{
        .andar,
        .correr,
        .parar,
        .pegar,
        .andar,
        .parar,
        .soltar,
        .diagnosticar,
    };

    robo.executar(comandos[0..], 0);
}