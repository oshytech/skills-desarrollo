# Registro de cambios

Una sección por versión, con la más reciente arriba. El número de versión sigue este criterio:

- **Mayor** (2.0.0): cambia el nombre de alguna skill, desaparece alguna o cambia el instalador de forma que haya que hacer algo al actualizar.
- **Menor** (1.1.0): skills, ficheros de apoyo o evals nuevos, y cambios en el procedimiento de una skill.
- **Parche** (1.0.1): correcciones de texto, de evals o de scripts que no cambian lo que hace una skill.

Cómo actualizar las skills que ya tienes instaladas está en el apartado «Versión y actualizaciones» del `README.md`.

## 1.0.0 - 2026-12-07

Primera versión.

### Skills

- Quince skills para Claude Code y Codex: `adr`, `analisis-legacy`, `commits-convencionales`, `depuracion-sistematica`, `diseno-api-rest`, `documentacion-tecnica`, `estrategia-testing`, `migraciones-bd`, `plan-implementacion`, `pull-request`, `refactor-seguro`, `revision-codigo`, `revision-seguridad`, `spec-funcional` y `tdd`.
- Veinte ficheros de apoyo: ocho referencias, diez plantillas y dos scripts (`nuevo-adr.sh` y `zonas-calientes.sh`).
- Frontmatter limitado a `name` y `description`, más `argument-hint` en cuatro skills, para que se carguen igual en las dos herramientas.

### Evals

- Un eval de activación por skill, con 20 consultas: 300 en total.
- Un eval de resultado por skill, con 3 casos: 45 en total.
- Se entregan diseñados, no ejecutados.

### Instalador

- `instalar.sh` con `--listar`, `--todas`, `--skills`, `--destino`, `--herramienta`, `--sin-evals`, `--dry-run`, `--forzar` y `--desinstalar`.
- Pruebas del instalador y de los dos scripts en `tests/`.

### Guías

- `guia/anatomia-de-una-skill.md`
- `guia/probar-las-skills.md`
- `guia/adaptar-una-skill-a-tu-equipo.md`
- `guia/seguridad-de-skills.md`
