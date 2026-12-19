# Recomendaciones y Conclusiones - Tarea Corta I

**Curso:** Redes (IC 7602) - Verano 2026-2027
**Tecnológico de Costa Rica - Escuela de Ingeniería en Computación**
**Integrantes:** Daniel Campos - 2023117952

---
# Conclusiones y recomendaciones
## 1. Usar etiquetas de imagen explícitas

El pod2 con `centos:latest` quedó en `ImagePullBackOff` porque esa etiqueta ya no existe en el registro. Con `centos:7` arrancó sin problema. Después de eso dejamos de confiar en `latest`: una etiqueta que puede cambiar o desaparecer hace que el mismo YAML funcione hoy y falle mañana. Conviene fijar la versión, como en `python:3.14.2-bookworm` y `nginx:1.14.2`.

## 2. Leer los eventos antes de adivinar

Para entender el error del punto anterior bastó con `kubectl describe pod -n ns2 pod`. La sección `Events` decía que el manifiesto de la imagen no se encontraba. Sin ese comando habríamos perdido tiempo revisando el YAML sin saber qué buscar. Cuando algo falla, primero `get`, luego `describe` y al final `logs`.

## 3. Un pod suelto no se recupera solo

Cuando borramos uno de los pods de `pod1.yaml`, nadie lo volvió a crear. En cambio, si borramos un pod `nginx-*` del Deployment, aparecía otro casi de inmediato. La diferencia es que el Deployment tiene un ReplicaSet que compara las réplicas existentes con las pedidas. Un `kind: Pod` no tiene nada que lo vigile, así que en la práctica solo sirve para pruebas como `exec`, `ping` y DNS.

## 4. Kubernetes trabaja con estados deseados

Pasar `replicas: 3` a `replicas: 10` en el `deployment.yaml` y correr `kubectl apply` fue suficiente. No le dijimos al clúster que creara siete pods, le dijimos cuántos queríamos y él calculó la diferencia. Por eso los YAML deben vivir en el repositorio y no conviene tocar el clúster a mano, porque esos cambios no quedan registrados en ninguna parte.

## 5. Los namespaces ordenan, pero no aíslan la red

Tres pods se llamaban `pod` y convivían sin conflicto en `ns1`, `ns2` y `ns3`. Aun así, desde el pod de `ns3` pudimos hacer `curl nginx-service.ns1.svc.cluster.local` y recibir la página de nginx. Un namespace separa nombres y recursos, pero no bloquea el tráfico entre ellos. Para eso haría falta una `NetworkPolicy`, que esta tarea no cubre.

## 6. No depender de la IP de un pod

Las IPs de los pods cambian cada vez que se recrean. El Service resuelve esto con un nombre DNS y una IP estables, y reparte el tráfico entre los pods cuyo label coincide con su `selector`. Al ejecutar `kubectl describe svc` vimos la lista de Endpoints con las IPs de los pods de nginx, y esa lista se actualizó sola al cambiar las réplicas.

## 7. Elegir el tipo de Service según quién necesita llegar

ClusterIP sirve para tráfico interno y es el valor por defecto. NodePort abre un puerto entre 30000 y 32767 en el nodo, y por eso pudimos entrar a `127.0.0.1:PUERTO` desde el navegador. LoadBalancer pide un balanceador externo al proveedor de nube, y Ingress enruta HTTP y HTTPS hacia varios Services según el host o la ruta. Nosotros no usamos los dos últimos, pero la regla que sacamos es exponer lo mínimo necesario: ClusterIP por defecto y abrir solo lo que alguien de afuera tenga que usar.

## 8. `port-forward` no es un tipo de servicio

Al principio nos pareció que `kubectl port-forward` hacía lo mismo que NodePort, porque en ambos casos terminábamos viendo nginx en el navegador. Pero `port-forward` es un proxy que corre mientras el comando siga abierto, y al presionar ctrl-c se acaba. NodePort es configuración del clúster y sigue ahí. Lo usamos para depuración y para llegar a Kibana, no para exponer nada de forma permanente.

## 9. Un chart, varios releases

El chart `app` se instaló dos veces: una con los valores por defecto y otra como `app-nereo`, con `values/nereo.yaml`. Ese archivo cambió el nombre, el namespace a `turing-ns1`, y las réplicas a 5 de nginx y 7 de la API. No copiamos ningún YAML, solo cambiamos valores. Esto es lo que más nos convenció de Helm: las plantillas se escriben una vez y cada ambiente solo necesita su archivo de valores.

## 10. El orden de instalación importa y hay que documentarlo

Los tres charts dependen unos de otros. `bootstrap` crea los namespaces `turing-*` e instala el operador de Elastic, `persistent` necesita el namespace `turing-ns4` y ese operador para levantar Elasticsearch y Kibana, y `app` va al final. Además, `bootstrap` declara `eck-operator` como dependencia, así que hay que correr `helm dependency update` antes del `helm install`. Si no, falla. Todo esto, junto con los comandos de `helm uninstall`, quedó escrito en el README para que alguien pueda levantar el proyecto desde cero sin preguntarnos.

