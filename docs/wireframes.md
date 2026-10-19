# Wireframes (baja fidelidad)

Bocetos para alinear la estructura antes de diseñar en detalle. Se basan en los principios de UX de [PLAN.md](../PLAN.md#4-principios-de-ux-minimalista): una acción principal por pantalla, números grandes y color solo con significado.

## Lenguaje visual

| Elemento | Decisión |
|---|---|
| Base | Material 3 con la paleta de goalssis.org: marca esmeralda `#059669` (`#10B981` en oscuro) y superficies grises neutras; claro y oscuro |
| Color con significado | Ingreso: verde de la marca · Gasto: rosa · Alerta: ámbar. El resto en neutros |
| Logo | El de goalssis.org (`favicon.svg`): círculo `#1EA38C` con línea de tendencia `#0F172A` |
| Tipografía | Roboto del sistema. Montos en `displaySmall`/`headlineMedium` con cifras tabulares |
| Formas | Tarjetas con radio 16, sin sombras fuertes (elevación tonal) |
| Iconos | Material Symbols Outlined |
| Espaciado | Escala de 4 (8 / 12 / 16 / 24). Margen lateral de 16 |
| Carga | Skeletons, no spinners |

## Navegación

```
┌──────────────────────────────────┐
│                                  │
│           (contenido)            │
│                                  │
├──────┬──────┬──────┬──────┬──────┤
│  ⌂   │  ≡   │ (+)  │  ◔   │  ⋯   │
│Inicio│Movim.│      │Presup│ Más  │
└──────┴──────┴──────┴──────┴──────┘
```
"Más" agrupa: Ahorro, Pagos programados, Categorías, Cuentas, Tarjetas, Perfil y ajustes.

## Login

```
┌──────────────────────────────────┐
│                                  │
│              ◎ Goals             │
│    Finanzas personales, simples  │
│                                  │
│  ┌────────────────────────────┐  │
│  │ Email                      │  │
│  └────────────────────────────┘  │
│  ┌────────────────────────────┐  │
│  │ Contraseña             👁  │  │
│  └────────────────────────────┘  │
│              ¿Olvidaste tu clave?│
│                                  │
│  ┌────────────────────────────┐  │
│  │        Iniciar sesión      │  │
│  └────────────────────────────┘  │
│                                  │
│     ¿No tienes cuenta? Regístrate│
└──────────────────────────────────┘
```

## Dashboard (Inicio)

```
┌──────────────────────────────────┐
│ Hola 👋               Oct 2026 ▾ │
│                                  │
│  Balance del mes                 │
│  $ 1.245,30                      │  ← número grande
│                                  │
│ ┌──────────────┐┌──────────────┐ │
│ │ ↓ Ingresos   ││ ↑ Gastos     │ │
│ │ $ 3.200,00   ││ $ 1.954,70   │ │
│ └──────────────┘└──────────────┘ │
│                                  │
│  En qué gastaste          Ver ›  │
│ ┌──────────────────────────────┐ │
│ │   ◯ dona    ● Comida   32%   │ │
│ │             ● Casa     25%   │ │
│ │             ● Transp.  14%   │ │
│ └──────────────────────────────┘ │
│                                  │
│  Últimos movimientos      Ver ›  │
│  🛒 Supermercado      − $ 54,20  │
│  💼 Salario         + $ 3.200,00 │
│  ☕ Café               − $ 3,50  │
└──────────────────────────────────┘
```

## Movimientos

```
┌──────────────────────────────────┐
│ Movimientos               ⚲  ⏷   │  ← buscar / filtros
│ [Todos] [Gastos] [Ingresos]      │  ← chips
│                                  │
│ HOY                     − $ 57,70│
│  🛒 Supermercado      − $ 54,20  │
│     Comida · Visa ••42           │
│  ☕ Café               − $ 3,50  │
│                                  │
│ AYER                  + $ 3.200  │
│  💼 Salario         + $ 3.200,00 │
│     Ingresos · Cuenta nómina     │
│                                  │
│ ← deslizar para borrar           │
└──────────────────────────────────┘
```

## Agregar transacción (bottom sheet desde +)

```
┌──────────────────────────────────┐
│            ───                   │
│     [ Gasto ]   Ingreso          │
│                                  │
│            $ 54,20               │  ← monto enorme
│                                  │
│ Categoría                        │
│ (🛒Comida) (🏠Casa) (🚗Transp) ›  │  ← recientes primero
│ Cuenta  Visa ••42 ▾   Hoy ▾      │
│ Nota (opcional) ________________ │
│                                  │
│ ┌────┬────┬────┐                 │
│ │ 1  │ 2  │ 3  │                 │
│ │ 4  │ 5  │ 6  │   ┌──────────┐  │
│ │ 7  │ 8  │ 9  │   │ Guardar  │  │
│ │ ,  │ 0  │ ⌫  │   └──────────┘  │
│ └────┴────┴────┘                 │
└──────────────────────────────────┘
```
Meta: monto → categoría → Guardar en menos de 5 segundos.

## Presupuestos

```
┌──────────────────────────────────┐
│ Presupuestos                 +   │
│                                  │
│ Comida                $320/$400  │
│ ████████████████░░░░   80%  ⚠    │  ← ámbar ≥ 80%
│                                  │
│ Transporte            $90/$150   │
│ ████████████░░░░░░░░   60%       │
│                                  │
│ Ocio                  $130/$100  │
│ ████████████████████  130%  ✕    │  ← rojo si excede
└──────────────────────────────────┘
```

## Perfil y ajustes

```
┌──────────────────────────────────┐
│ ◯ Nombre Apellido                │
│   tu@email.com                   │
│                                  │
│ Cuenta                           │
│  Nombre y email               ›  │
│  Cambiar contraseña           ›  │
│ Preferencias                     │
│  Moneda               USD     ›  │
│  Idioma               Español ›  │
│  Tema                 Sistema ›  │
│                                  │
│  Cerrar sesión                   │
│               v1.0.0             │
└──────────────────────────────────┘
```

## Estados vacíos

```
        ◌
  Aún no hay movimientos
  Toca + para registrar tu primer gasto
```
