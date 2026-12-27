# neutrino-oe-core

Самостоятельная сборка NI Neutrino для Formuler F1, F3, F4 и F4 Turbo
на Yocto Scarthgap. Аппаратная адаптация проверялась на F3.

## Три репозитория проекта

| Репозиторий | Назначение |
| --- | --- |
| [neutrino-oe-core](https://github.com/sid8796/neutrino-oe-core) | Сборка, BSP, зависимости, дистрибутив, образ и softcam-рецепты |
| [ni-neutrino / formuler3](https://github.com/sid8796/ni-neutrino/tree/formuler3) | GUI, первый модельный коммит Add Formuler F3 |
| [ni-libstb-hal / formuler3](https://github.com/sid8796/ni-libstb-hal/tree/formuler3) | HAL, регистрация модели и консервативные аппаратные возможности |

GUI и HAL являются настоящими форками neutrino-images с сохранённой историей.
Ветки master содержат upstream; рабочая ветка порта — formuler3, основанная
на ревизиях, использованных в проверенной на ресивере сборке. Рецепты указывают
на конкретные SHA этой ветки. Регистрация F3 хранится в коммитах форков;
внешние патчи регистрации удалены из core. Оставшиеся общие исправления
сборки временно применяются из meta-neutrino.

## Структура

```text
bitbake/                 # закреплённый подмодуль
openembedded-core/       # закреплённый подмодуль
meta-openembedded/       # закреплённый подмодуль; выбранные слои библиотек
meta-formuler/           # BSP для четырёх моделей Formuler
meta-neutrino/           # GUI/HAL-рецепты, общие зависимости, distro и образ
  recipes-neutrino/images/           # образ Formuler и часовые пояса
  recipes-neutrino/neutrino-softcams/ # OSCam, CCcam и общий ni-camd-control
    neutrino-plugin-softcams-cccam/ # CCcam.cfg
    neutrino-plugin-softcams-oscam/ # OSCam config files
    ni-camd-control/ # camd и softcam init scripts
    softcam-support.inc
  recipes-devtools/lua/               # Lua runtime modules и NI compatibility patch
scripts/
```

Отдельный meta-openpli не нужен. Используемые общие рецепты перенесены
с сохранением происхождения и лицензий: см. PROVENANCE.md.

## Сборка в Linux / WSL2 Ubuntu 24.04

Размещайте checkout внутри Linux home. Установите build-essential, chrpath,
cpio, diffstat, file, gawk, git, locales, python3, python3-pexpect, python3-pip,
python3-jinja2, socat, texinfo, unzip, wget, xz-utils, zstd, lz4,
libacl1, libssl-dev, zip, gettext, subversion, default-jre-headless.
На build host должна быть доступна en_US.UTF-8.

```sh
git clone https://github.com/sid8796/neutrino-oe-core.git
cd neutrino-oe-core
MACHINE=formuler3 make image
MACHINE=formuler3 make feed
```

Makefile сам синхронизирует и инициализирует все подмодули, настраивает
каталог сборки и запускает BitBake. Текущие значения MACHINE:
`formuler1`, `formuler3`, `formuler4` и `formuler4turbo`. Цель `image`
собирает `ni-formuler-image`; цель `feed` строит индекс IPK-пакетов через
`bitbake ni-formuler-feed`. Эта цель собирает указанные ниже feed-пакеты,
затем обновляет индексы `Packages.gz`.

Рецепт `ni-formuler-feed` наследует стандартный `package-index` и по умолчанию
обеспечивает пакетами OSCam-Emu, CCcam и `ni-camd-control`. Дополнительные
рецепты для feed можно перечислить в `FORMULER_FEED_PACKAGES` в `local.conf`.
IPK-файлы и индексы сохраняются в `build/<MACHINE>/tmp/deploy/ipk/`: общие
пакеты в `all/`, архитектурные — в `mips32el/`, машинные — в каталоге модели.

Параллельность по умолчанию настроена как в OpenPLi: `BB_NUMBER_THREADS` и
`PARALLEL_MAKE` используют число CPU, доступное команде `nproc`. Чтобы задать
значения вручную, передайте переменные при запуске `make`, например:

```sh
MACHINE=formuler3 BB_NUMBER_THREADS=4 PARALLEL_MAKE="-j 8" make image
```

Кэш скачанных исходников и sstate общий для машин, как в OpenPLi:
`sources/` и `build/sstate-cache/`. Каталоги можно переопределить через
`DL_DIR` и `SSTATE_DIR`.

Для переноса уже скачанного кэша из старой сборки F3 выполните один раз,
когда BitBake не запущен:

```sh
mkdir -p sources build/sstate-cache
cp -an build/formuler3/downloads/. sources/
cp -an build/formuler3/sstate-cache/. build/sstate-cache/
```

По умолчанию каталог сборки — `build/<MACHINE>`. Его можно изменить:

```sh
MACHINE=formuler3 BUILD_DIR="$HOME/neutrino-build-clean" make image
MACHINE=formuler3 BUILD_DIR="$HOME/neutrino-build-clean" make feed
```

Для другой модели замените значение `MACHINE` в командах `make`. Для
изолированной сборки задайте отдельный `BUILD_DIR`.
Цель `ni-formuler3-image` также доступна при `MACHINE = "formuler3"`.

Makefile не привязан к конкретной линейке ресиверов. Для будущего слоя,
например `meta-vu`, можно передать дополнительные слои и переопределить цели:

```sh
MACHINE=vuplus4k EXTRA_LAYERS="$PWD/meta-vu" IMAGE_TARGET=vuplus-image make image
MACHINE=vuplus4k EXTRA_LAYERS="$PWD/meta-vu" make feed
```

Новый слой должен быть добавлен в репозиторий (или объявлен как подмодуль),
а его MACHINE и recipes — поддержаны Yocto слоями проекта. Для новой модели
также нужно добавить её в `scripts/setup.py`, где сейчас задан список Formuler.
Подмодули, объявленные в `.gitmodules`, Makefile обновляет рекурсивно.

USB ZIP находится в `tmp/deploy/images/<MACHINE>/`. Для проверки ZIP на F3
используйте `python3 scripts/check_deploy.py /путь/к/архиву.zip`.

В образе: Linux 4.10.6, vendor DVB-модули, NI GUI/HAL, Lua, частичная
русская локаль и шрифты, 88x2bu, Wi-Fi hooks, serial getty и SSH/SFTP.
Личных паролей Wi-Fi и персональных списков каналов в репозитории нет.
FTP-сервер в базовом образе не предустановлен; используйте SFTP на порту 22.
Auto DiSEqC оставлен выключенным по просьбе пользователя.

HAL объявляет один слот CI на каждой из четырёх моделей. Для F1 задан
8-символьный VFD, для F3, F4 и F4 Turbo — четырёхзначный LED. На F3
проверены часы и глубокое выключение из Neutrino, запущенного с USB.
Дисплей F1 и работа CAM-модулей ещё требуют проверки на ресиверах.
Поддержка CEC и PiP пока не подтверждена.
Специфические аудио-исключения других моделей не переносились без проверки F3.
Полная сборка из этого отдельного core завершена 2026-11-04. USB-архив прошёл
проверку структуры, целостности gzip и размеров разделов. Загрузка нового образа
на ресивере ещё не проверялась; результаты проверок — VALIDATION.md.

## Обновления upstream GUI и HAL

Пример для GUI (для HAL замените имя репозитория):

```sh
git clone -b formuler3 https://github.com/sid8796/ni-neutrino.git
cd ni-neutrino
git remote add upstream https://github.com/neutrino-images/ni-neutrino.git
git fetch upstream
git merge upstream/master
# разрешить возможные конфликты и проверить изменения
git push origin formuler3
```

После слияния обновите SRCREV в соответствующем рецепте core и rev в
sources.lock.json. Затем проверьте оставшиеся внешние патчи, разбор BitBake,
сборку и оборудование. Закреплённая сборка не меняется автоматически после push.

## Пакеты IPK

Образ сохраняет локальную базу установленных пакетов. На ресивере можно
выполнить `opkg list-installed` и установить совместимый локальный IPK
через `opkg install /tmp/package.ipk`. Адреса онлайн-фидов задаются отдельно.

## Softcam

При обновлении существующей сборки уберите `meta-softcams` из
`conf/bblayers.conf`. Рецепты софткамов перенесены в слой `meta-neutrino`.

OSCam-Emu и CCcam входят в образ `ni-formuler-image` вместе с зависимостями.
Собрать IPK отдельно можно следующими командами.

```sh
bitbake neutrino-plugin-softcams-oscam-emu
bitbake neutrino-plugin-softcams-cccam
```

OSCam: /var/tuxbox/config/oscam-emu/oscam.conf, oscam.server, oscam.user.
Для локального DVBAPI Neutrino задайте в секции [dvbapi] enabled = 1 и pmt_mode = 1.
Управление OSCam доступно в меню «Сервис → Camd control». При запуске образа OSCam стартует, если был включён в меню.
CCcam: /var/keys/CCcam.cfg. Учётные данные не поставляются. Управление:
/etc/init.d/softcam.oscam-emu или /etc/init.d/softcam.cccam.


