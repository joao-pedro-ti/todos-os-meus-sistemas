#include <iostream>
#include <cmath>
#include <string>
#include <vector>
#include <stdexcept>
#include <iomanip>
#include <algorithm>

// ============================================
// 1. DOMAIN
// ============================================

struct Projectile {
    double velocity;
    double angle;
    double gravity;
    double airResistance;
};

struct Position {
    double x;
    double y;
};

struct PhysicsResult {
    double maximumHeight;
    double horizontalRange;
    double flightTime;
};

struct Target {
    double x;
    double y;
    double radius;
};

struct GameState {
    int score;
    int level;
    int attempts;
    bool finished;
};

struct SimulationResult {
    bool hit;
    Position finalPosition;
    PhysicsResult physics;
};

// ============================================
// 2. CONSTANTS
// ============================================

constexpr double PI = 3.14159265358979323846;
constexpr double GRAVITY = 9.81;
constexpr double TIME_STEP = 0.01;
constexpr double MAX_VELOCITY = 300.0;

// ============================================
// 3. VALIDATION
// ============================================

void validateProjectile(const Projectile& projectile) {

    if (!std::isfinite(projectile.velocity) ||
        !std::isfinite(projectile.angle) ||
        !std::isfinite(projectile.gravity) ||
        !std::isfinite(projectile.airResistance)) {
        throw std::invalid_argument("Valores físicos inválidos.");
    }

    if (projectile.velocity <= 0 ||
        projectile.velocity > MAX_VELOCITY) {
        throw std::invalid_argument("Velocidade inválida.");
    }

    if (projectile.angle < 0 || projectile.angle > 90) {
        throw std::invalid_argument("Ângulo deve estar entre 0 e 90 graus.");
    }

    if (projectile.gravity <= 0) {
        throw std::invalid_argument("Gravidade inválida.");
    }

    if (projectile.airResistance < 0 ||
        projectile.airResistance > 1) {
        throw std::invalid_argument("Resistência do ar inválida.");
    }
}

void validateTarget(const Target& target) {

    if (!std::isfinite(target.x) ||
        !std::isfinite(target.y) ||
        !std::isfinite(target.radius) ||
        target.x < 0 ||
        target.y < 0 ||
        target.radius <= 0) {
        throw std::invalid_argument("Alvo inválido.");
    }
}

// ============================================
// 4. MATHEMATICAL FUNCTIONS
// ============================================

double toRadians(double degrees) {
    return degrees * PI / 180.0;
}

double calculateHorizontalVelocity(
    const Projectile& projectile
) {
    return projectile.velocity *
        std::cos(toRadians(projectile.angle));
}

double calculateVerticalVelocity(
    const Projectile& projectile
) {
    return projectile.velocity *
        std::sin(toRadians(projectile.angle));
}

// ============================================
// 5. PROJECTILE PHYSICS
// ============================================

Position calculatePosition(
    const Projectile& projectile,
    double time
) {

    const double vx = calculateHorizontalVelocity(projectile);
    const double vy = calculateVerticalVelocity(projectile);

    const double drag = projectile.airResistance;

    if (drag == 0) {
        return {
            vx * time,
            vy * time -
                0.5 * projectile.gravity * time * time
        };
    }

    const double factor =
        std::exp(-drag * time);

    const double x =
        vx * (1.0 - factor) / drag;

    const double y =
        (vy + projectile.gravity / drag) *
            (1.0 - factor) / drag -
        projectile.gravity * time / drag;

    return {x, y};
}

// ============================================
// 6. FLIGHT TIME
// ============================================

double calculateFlightTime(
    const Projectile& projectile
) {

    const double vy =
        calculateVerticalVelocity(projectile);

    if (projectile.airResistance == 0) {
        return 2.0 * vy / projectile.gravity;
    }

    const double drag = projectile.airResistance;

    return std::log(
        1.0 + drag * vy / projectile.gravity
    ) / drag;
}

// ============================================
// 7. MAXIMUM HEIGHT
// ============================================

double calculateMaximumHeight(
    const Projectile& projectile
) {

    const double vy =
        calculateVerticalVelocity(projectile);

    const double drag = projectile.airResistance;

    if (drag == 0) {
        return (vy * vy) /
            (2.0 * projectile.gravity);
    }

    const double time =
        std::log(
            1.0 + drag * vy / projectile.gravity
        ) / drag;

    return calculatePosition(projectile, time).y;
}

// ============================================
// 8. HORIZONTAL RANGE
// ============================================

double calculateRange(
    const Projectile& projectile
) {

    const double flightTime =
        calculateFlightTime(projectile);

    return calculatePosition(
        projectile,
        flightTime
    ).x;
}

// ============================================
// 9. PHYSICS REPORT
// ============================================

PhysicsResult generatePhysicsReport(
    const Projectile& projectile
) {

    validateProjectile(projectile);

    return {
        calculateMaximumHeight(projectile),
        calculateRange(projectile),
        calculateFlightTime(projectile)
    };
}

// ============================================
// 10. TARGET DETECTION
// ============================================

bool isTargetHit(
    const Position& position,
    const Target& target
) {

    const double dx = position.x - target.x;
    const double dy = position.y - target.y;

    const double distance =
        std::sqrt(dx * dx + dy * dy);

    return distance <= target.radius;
}

// ============================================
// 11. TRAJECTORY SIMULATION
// ============================================

SimulationResult simulateProjectile(
    const Projectile& projectile,
    const Target& target,
    double time = 0.0
) {

    const double flightTime =
        calculateFlightTime(projectile);

    const Position position =
        calculatePosition(projectile, time);

    if (time >= flightTime) {

        return {
            isTargetHit(position, target),
            position,
            generatePhysicsReport(projectile)
        };
    }

    if (isTargetHit(position, target)) {

        return {
            true,
            position,
            generatePhysicsReport(projectile)
        };
    }

    return simulateProjectile(
        projectile,
        target,
        time + TIME_STEP
    );
}

// ============================================
// 12. DIFFICULTY SYSTEM
// ============================================

Target generateTarget(int level) {

    if (level <= 1) {
        return {80, 0, 8};
    }

    if (level <= 3) {
        return {120, 0, 6};
    }

    if (level <= 5) {
        return {180, 0, 5};
    }

    return {
        200.0 + level * 15.0,
        0,
        4
    };
}

// ============================================
// 13. SCORE SYSTEM
// ============================================

int calculateScore(
    const SimulationResult& result,
    int level
) {

    if (!result.hit) {
        return 0;
    }

    return 100 * level;
}

// ============================================
// 14. GAME STATE
// ============================================

GameState updateGameState(
    const GameState& current,
    const SimulationResult& result
) {

    GameState updated = current;

    updated.attempts++;

    if (result.hit) {
        updated.score +=
            calculateScore(result, current.level);

        updated.level++;
    }

    if (updated.attempts >= 10) {
        updated.finished = true;
    }

    return updated;
}

// ============================================
// 15. PROJECTILE FACTORY
// ============================================

Projectile createProjectile(
    double velocity,
    double angle,
    double resistance = 0
) {

    Projectile projectile{
        velocity,
        angle,
        GRAVITY,
        resistance
    };

    validateProjectile(projectile);

    return projectile;
}

// ============================================
// 16. GAME ENGINE
// ============================================

class GameEngine {

private:

    GameState state{
        0,
        1,
        0,
        false
    };

public:

    void launch(
        const Projectile& projectile,
        const Target& target
    ) {

        if (state.finished) {
            throw std::runtime_error("Partida encerrada.");
        }

        validateProjectile(projectile);
        validateTarget(target);

        const SimulationResult result =
            simulateProjectile(projectile, target);

        state = updateGameState(state, result);

        std::cout << "\n========== RESULTADO ==========\n";

        std::cout << "Alvo atingido: "
                  << (result.hit ? "SIM" : "NAO")
                  << "\n";

        std::cout << "Posicao final X: "
                  << result.finalPosition.x
                  << "\n";

        std::cout << "Posicao final Y: "
                  << result.finalPosition.y
                  << "\n";

        std::cout << "Altura maxima: "
                  << result.physics.maximumHeight
                  << " metros\n";

        std::cout << "Alcance: "
                  << result.physics.horizontalRange
                  << " metros\n";

        std::cout << "Tempo de voo: "
                  << result.physics.flightTime
                  << " segundos\n";

        std::cout << "Pontuacao: "
                  << state.score
                  << "\n";

        std::cout << "Nivel: "
                  << state.level
                  << "\n";

        std::cout << "Tentativas: "
                  << state.attempts
                  << "\n";
    }

    GameState getState() const {
        return state;
    }
};

// ============================================
// 17. RECURSIVE GAME SESSION
// ============================================

void runGame(GameEngine& game) {

    const GameState state = game.getState();

    if (state.finished) {

        std::cout << "\n========== FIM DE JOGO ==========\n";

        std::cout << "Pontuacao final: "
                  << state.score
                  << "\n";

        return;
    }

    std::cout << "\n========== NOVO LANCAMENTO ==========\n";

    std::cout << "Nivel: "
              << state.level
              << "\n";

    std::cout << "Informe a velocidade inicial (m/s): ";

    double velocity;

    if (!(std::cin >> velocity)) {
        throw std::runtime_error("Entrada de velocidade inválida.");
    }

    std::cout << "Informe o angulo (graus): ";

    double angle;

    if (!(std::cin >> angle)) {
        throw std::runtime_error("Entrada de ângulo inválida.");
    }

    std::cout << "Informe a resistencia do ar (0 a 1): ";

    double resistance;

    if (!(std::cin >> resistance)) {
        throw std::runtime_error("Entrada de resistência inválida.");
    }

    const Projectile projectile =
        createProjectile(
            velocity,
            angle,
            resistance
        );

    const Target target =
        generateTarget(state.level);

    std::cout << "Alvo localizado a "
              << target.x
              << " metros.\n";

    game.launch(projectile, target);

    runGame(game);
}

// ============================================
// 18. MAIN
// ============================================

int main() {

    try {

        std::cout << std::fixed
                  << std::setprecision(2);

        std::cout << "================================\n";
        std::cout << "      JOGO DE PROJETEIS\n";
        std::cout << "================================\n";

        GameEngine game;

        runGame(game);

    }
    catch (const std::exception& error) {

        std::cerr << "\nERRO: "
                  << error.what()
                  << "\n";

        return 1;
    }

    return 0;
}