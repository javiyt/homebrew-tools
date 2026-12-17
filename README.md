# Homebrew tools

Servidor de Draw Things para Mac con Apple Silicon. El tap distribuye una fórmula
que descarga el ejecutable oficial. No incluye modelos ni claves.

    brew install javiyt/tools/drawthings-server
    brew test javiyt/tools/drawthings-server
    brew services run drawthings-server
    tail -n 40 "$(brew --prefix)/var/log/drawthings-server.log"
    cat ~/.drawthings/server.key
    brew services stop drawthings-server

También puedes ejecutar drawthings-server en primer plano y pararlo con Ctrl+C.
Elige un único modo. No uses sudo. Sin argumentos el lanzador configura el servidor.
Con argumentos se invoca el binario directamente con sus propios valores por defecto.

En el primer arranque se crea ~/.drawthings/models y se genera una clave si falta.
Mantén la clave en privado. El servidor recibe la clave por argumento, visible
para usuarios locales con acceso a los argumentos del proceso. Usa una LAN de confianza.
En el MacBook abre Server Offload, selecciona Mac Studio, activa TLS y usa esa clave.
Si hay VPN o varias interfaces, fija la IPv4 privada del Studio antes del arranque.

    mkdir -p ~/.drawthings
    echo 192.168.1.100 > ~/.drawthings/address

Sustituye la IP de ejemplo. Borra solo el archivo address para volver a la detección automática.
Comprueba el puerto desde el portátil con nc -vz IP_DEL_STUDIO 7859.
El directorio inicial estará vacío salvo que ya tengas modelos. Para compartir
los de la aplicación del Studio puedes crear el enlace siguiente ANTES del primer
arranque si la carpeta de la aplicación existe y aún no hay carpeta models.

    mkdir -p ~/.drawthings
    source_dir="$HOME/Library/Containers/com.liuliu.draw-things/Data/Documents/Models"
    test -d "$source_dir" && test ! -e ~/.drawthings/models && ln -s "$source_dir" ~/.drawthings/models

## Actualizaciones

La acción revisa la última release cada día a las 06:17 UTC y permite ejecución manual.
Necesita permiso de escritura en main. Si cambia el nombre del archivo o falta el
digest, falla sin actualizar. El SHA-256 comprueba la descarga frente a los metadatos
de GitHub. No es una firma independiente del autor. Si cambia la CLI revisa el lanzador
en scripts/formula.rb.in y la fórmula generada. Para actualizar en el Mac, para el
servidor si está en ejecución y usa los siguientes comandos.

    brew update
    brew upgrade javiyt/tools/drawthings-server
    brew test javiyt/tools/drawthings-server

Inícialo de nuevo cuando lo necesites. Si se desactiva el cron por inactividad,
reactívalo en Actions o ejecuta bash scripts/update.sh y publica el cambio.
