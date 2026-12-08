# Juramento — app de ciudadanía (iOS)

App nativa en SwiftUI para prepararse para el examen de ciudadanía de EE. UU. y seguir casos de USCIS.

## Primera versión (0.1)

- **Estudiar**: las 128 preguntas oficiales de USCIS (versión 2025), con traducción al español, explicaciones y lectura en voz alta en inglés. Repaso inteligente según tu progreso.
- **Simulacro**: entrevista simulada con las reglas reales (20 preguntas, 12 para aprobar; 10 y 6 con la regla 65/20).
- **Mis casos**: consulta y seguimiento de casos de USCIS por número de recibo.
- **Ajustes**: regla 65/20, traducción, respuestas locales (senador, representante, gobernador, capital).

## Cómo abrirla en Xcode

Requisitos: Xcode y [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
xcodegen generate
open Ciudadania.xcodeproj
```

En Xcode: selecciona el target **Ciudadania** → *Signing & Capabilities* → elige tu equipo (tu Apple ID). Conecta el iPhone, selecciónalo arriba y pulsa ▶︎.

## Datos

`Ciudadania/Resources/civics2025.json` contiene las preguntas oficiales de USCIS
(M-1778, 09/25). Las preguntas 30, 38, 39 y 57 cambian con el tiempo; hay que verificarlas en uscis.gov.
