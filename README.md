# openwrt-ln1400

Исходники и CI для **экспериментальной сборки OpenWrt под Linksys LN1400**.

> **Важно:** репозиторий не прошивает устройство и не содержит инструкций по
> прошивке. Главный профиль называется `experimental`: DTS, образ eMMC и
> калибровочные данные Wi-Fi ещё не проверены на LN1400. Образ, собранный
> пайплайном, нельзя использовать для прошивки без отдельной аппаратной
> проверки и резервной копии.

## Что найдено

* LN1400 — Linksys/Belkin **OakSP1 / Rainier**, IPQ9574, стоковое ядро
  Linux 5.4.213 (32-bit ARM), FIT + squashfs, eMMC A/B.
* Официальный GPL-архив LN14 `1.0.14.216698` содержит ядро 5.4.213,
  конфигурацию с `CONFIG_CNSS2=y` и патчи OAKSP1 DTS. В патче есть узлы
  `qcn9224_pcie2`, `wifi6` и PCIe-to-QCN9224 топология.
* В upstream OpenWrt есть таргет `qualcommbe/ipq95xx` (Linux 6.18,
  aarch64) и примеры IPQ9574 + PCIe `17cb:1109` (Askey SBE1V1K), но **нет
  готового LN1400 profile/DTS**.
* Поэтому есть два разных маршрута: preparation официального QSDK/GPL
  исходника и экспериментальный mainline port. Они не эквивалентны и не
  должны выдаваться за готовую прошивку.

Подробности и ссылки: [docs/EVIDENCE.md](docs/EVIDENCE.md).

## Быстрый старт (только проверка)

Используйте **новый** `workdir`: патчи применяются к временной копии
OpenWrt, повторный запуск в том же каталоге ожидаемо завершится ошибкой
`git apply`.

```bash
git clone https://github.com/Se7ven/openwrt-ln1400.git
cd openwrt-ln1400
./scripts/build.sh --workdir /tmp/ln1400-check --check-only --skip-feeds
```

Проверка включает строгое применение патчей, `make defconfig` и выбор
профиля `linksys_ln1400_experimental`. Для компиляции DTS нужен Linux
v6.18 source:

```bash
./scripts/validate-dts.sh --kernel /path/to/linux-v6.18
```

## Экспериментальная сборка образа

```bash
./scripts/build.sh \
  --workdir /tmp/ln1400-build \
  --allow-experimental \
  --jobs 8
```

Без `--allow-experimental` реальная сборка намеренно запрещена. Артефакты
кладутся в `/tmp/ln1400-build/out/` и помечаются как experimental. Это
**не инструкция по прошивке**.

## Официальный GPL/QSDK source preparation

```bash
./scripts/fetch-gpl.sh --dest /tmp/ln14-gpl
python3 scripts/extract-gpl-dts.py \
  /tmp/ln14-gpl/publication/src/linux/patches/000_bsp_spf12_2_csu1_1.patch \
  arch/arm64/boot/dts/qcom/ipq9574-al02-c4.dts \
  /tmp/ln14-gpl/ipq9574-al02-c4.dts
```

Архив проверяется по SHA256. Для полного QSDK/OpenWrt образа нужны
проприетарные wireless modules/firmware и точная разметка eMMC; они
не включены в репозиторий и не подразумеваются как готовые.

## GitHub Actions

* `lint.yml` — синтаксис shell/Python, манифест патчей и YAML.
* `build.yml` — проверка патчей и конфигурации; при ручном запуске с
  `build=true` также собирает экспериментальный образ и загружает artifact.
  Авто-публикация релизов отключена.

## Структура

```
scripts/       fetch, strict patches, config, build, artifacts, validation
patches/       mainline DTS + image definition (strict git apply)
config/        pinned target/profile package configuration
docs/          evidence, build notes, safety
.github/       lint and opt-in build workflows
```
