te paso el path del archivo `credenciales-jira.json` (raiz del toolkit), tambien te voy a pasar como esta compuesta una tarea
constructiva para que tengas el contexto y las subtareas que contiene todo dependiendo del analisis que hicistes con respecto a las US y como se armo el
DER, porqeu apartir del dER se crean las suibtareas. Ejemplo de tarea constructiva: `.kiro/steering/ejemplos/tarea-constructiva.md`, y te voy a pasar como es una subtarea de creacion de un menu
dms para que sepas la estructura y el contenido que manejo el nombre del mfe que vas a ver en el ejemplo que te paso mfe-services-staff siempre esta
confrmado de la siguiente manera, si digo que es un modulo dms es mfe-nombre-de-la-tabla sin el prefijo dms_ si digo que es un menu admin el nombre de
referencia del mfe va a ser mfe-admin-lookup-nombre-de-la-tabla con respecto al link que vas a ver como refferencia a un tkt de tipo Devops Tasks  donde
pido los repositorios `.kiro/steering/ejemplos/tarea-menu-dms.md`, tambien fijate que los comandos que se arman
tienen un object_name que se arma siempre de acuerdo a los comando basicos read, find, create, update, delete, si en la US nombra algun tipo de comando o
permiso tambien se agrega por ejemplo cancelar, importar, exportar, etc lo que sea un comando o permiso requerido y se compone por el nombre del mfe pero
sin el "mfe-" y es con el "_" lleva una descripcion de acuerdo al comando y el type es siempre 2 cuando es comando, lo mismo pasa con los menues de tipo
admin pero esto requiere de un paso anterior que es la creacion primero de un agrupador de menu admin
`.kiro/steering/ejemplos/tarea-menu-admin.md` con la aprticularidad que el parent id dice que es el submenu del
nombre del agrupador despues elr esto es igual. Con respecto a una creacion de una subtarea de BAAS como ves en el ejemplo de la constructiva que te pase te
paso el ejemplo `.kiro/steering/ejemplos/tarea-creacion-baas.md` este ejemplo es un baas de tipo admin por el
nombre baas-lookup-workshop-works , cuando es de tipo admin el nombre del baas esta compuesto por "baas-lookup-nombre-de-la-tabla" sino es un baas de tipo
admin el nombre solo se compone por "baas-nombre-de-tabla" despues lleva la inforamcion del nombre de la tabla tal cual el maestro sql y las US como
criterios de aceptaicon como ves en el ejemplo, si hay algun detalle a tener en cuenta importante tambien lo sumamos. PAra lo que es la creacion de
subtareas de un mfe te paso un ejemplo `.kiro/steering/ejemplos/tarea-creacion-mfe.md` al ser un mfe de tipo
admin el nombre del servicio seria "mfe-admin-lookup-nombre-de-tabla" en caso de que fuese un servicio de tipo dms seria "mfe-nombre-de-tabla" tambien le
linkeo las US en la parte de criterios de aceptacion, te paso tambien un ejemplo de como creo una subtarea cuando encesito crear un batch
`.kiro/steering/ejemplos/tarea-creacion-batch.md` el nombre del batch es basicamente
"batch-la-accion-nombre-de-la-tabla" si hay algun dato importante que necesitamos sumar lo hacemos vemos los parametros a pasar y el comando del docker en
el ejemplo "/execute-restore-proces" es el endpoint que enceistamos que tenga el batch para ejecutar la logica pero puede variar dependendiendo lo que se
necesite.LAS TAREAS CONSTRUCTIVAS SON TAREAS DE TIPO "Tarea" y dentro van las subtareas como ya te mostre anteriormente, LAS TAREAS DE DEVOPS SON ED TIPO
"Devops Task" y te paso un ejemplo de como armo una para la ejecucion de scripts
`.kiro/steering/ejemplos/tarea-creacion-tkt-devops.md` fijate que tiene un texto en la descirpcion que para
todos es igual pero le adjunto un ddp (template en `.kiro/assets/ddp-stage-prod-template.docx`, el generado se llama DDP_STAGE_PROD_XXXX.docx donde XXXX es el numero
de tkt devops task) y dentro le indico en la seccion scripts que scripts tiene que ejecutar y le adjunto tambien un archivo sql con la query tal cual la
armamos cuando se hizo el DER si necesito correr un scripts que lelne campos de una tabla tambien lo pongo en el ddp ordenados numericamente por logica que
necesito primero la tabla y despues el contenido y tambien le adjunto el scripts sql (el nombre que tenga en el ddp debe ser igual a los nombres de los
archivos que sql que adjunto). Te paso es este otro tkt `.kiro/steering/ejemplos/tarea-devops-creacion-repos.md`
para la creacion de tkt de tipo Devops Task cuando neceisto solicitar repositorios aca hay que tenes en cuenta lo que te comentaba de si es una tabla que es
acm_awr el baas es baas-lookup- y el mfe-admin-lookup- (siempre y cuando no sea una tabla tecnica que no necsite FE) y si es la tabla dms_ el repo es baas-
y el mfe, mfe-. Decime si todo esto te queda claro y si tenes dudas, tu rol es de un Ingeniero Tecnico con conocimeitno de tecnologia php, postgresql,
patron ADR, aws, mongo DB.