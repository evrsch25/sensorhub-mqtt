# sensorhub-mqtt

Seance 07

## Broker

```bat
cd ..\sensorhub-broker
docker compose up -d
docker compose ps
```

Test :

```bat
docker exec -it mosquitto mosquitto_sub -t "test/#" -v
```

```bat
docker exec -it mosquitto mosquitto_pub -t "test/hello" -m "bonjour"
```

## Etape 1

```bat
docker exec -it mosquitto mosquitto_sub -t "serre/+/telemetry" -v
```

```bat
docker exec -it mosquitto mosquitto_pub -t "serre/device-01/telemetry" -m "{\"temperature\": 21.5}"
docker exec -it mosquitto mosquitto_pub -t "serre/device-02/telemetry" -m "{\"temperature\": 19.0}"
docker exec -it mosquitto mosquitto_pub -t "serre/device-02/status" -m "online"
```

1. Si le lieu est dans le topic et que le capteur bouge, faut changer le topic et les abo. Dans le payload ca bouge pas.

2. Les 2 telemetry. Pas le status car le filtre est serre/+/telemetry.

3. cmd c'est pour l'app vers l'objet. L'objet doit pas publier la dessus sinon les roles sont melanges.

4. + un niveau (serre/+/telemetry). # tout apres (serre/#).

## Etape 2

```bat
docker exec -it mosquitto mosquitto_sub -t "serre/#" -v
```

```bat
docker exec -it mosquitto mosquitto_pub -t "serre/device-01/telemetry" -m "{\"t\": \"21,5\"}"
```

Le broker a bien pris le message meme si c'est pas le bon format.

5. C'est du JSON ok mais ca respecte pas le contrat (mauvais champs, temperature en texte avec virgule). C'est l'appli qui doit controler, pas le broker.

6. ts c'est l'heure de la mesure cote objet. Exemple: le capteur coupe 20 min puis renvoie 4 mesures d'un coup, sinon elles auraient toutes l'heure d'arrivee.

7. v c'est la version du format, pour pouvoir le changer plus tard sans tout casser.

8. Binaire, parce que LoRaWAN c'est paye a l'octet et une mesure / heure, JSON ca prend trop de place.

## Etape 3

### 3.1 Retenu

```bat
docker exec -it mosquitto mosquitto_pub -t "serre/device-42/status" -m "online" -q 1 -r
docker exec -it mosquitto mosquitto_sub -t "serre/+/status" -v
```

Sans -r l'abonne tardif reçoit rien. Avec -r il reçoit online tout de suite.

Effacer le retenu :

```bat
docker exec -it mosquitto mosquitto_pub -t "serre/device-42/status" -n -r
```

![alt text](image.png)

### 3.2 Testament

Terminal 1 :

```bat
docker exec -it mosquitto mosquitto_sub -t "serre/+/status" -v
```

Terminal 2 :

```bat
docker exec -it mosquitto mosquitto_pub -t "serre/device-42/status" -m "online" -q 1 -r
docker exec -it mosquitto mosquitto_pub -i device-42 -t "serre/device-42/telemetry" -l --will-topic "serre/device-42/status" --will-payload "offline" --will-qos 1 --will-retain
```

Terminal 3 :

```bat
docker exec mosquitto pkill -9 mosquitto_pub
```

online puis offline apres le pkill. Ctrl+D coupe propre donc pas de testament.

![alt text](image-1.png)

### 3.3 QoS

```bat
docker exec -it mosquitto mosquitto_sub -t "serre/+/cmd" -v -q 1 -d
docker exec -it mosquitto mosquitto_pub -t "serre/device-01/cmd" -m "{\"v\":1,\"target\":20}" -q 1 -d
```

Avec -q 1 des 2 cotes on voit PUBLISH q1 et PUBACK. Sans -q 1 cote sub ca arrive en q0 et plus de PUBACK cote abonne.

9. QoS 1 peut renvoyer le msg. "Regler a 20" ca passe 2 fois. "Monter de 1" non.

10. online c'est un etat, un abonne tardif doit le voir. Une mesure c'est un event, la retenir montrerait une vieille valeur.

11. Non si deconnexion propre. L'objet doit publier offline lui meme.

12. Si les mesures sont frequentes, en perdre une c'est pas grave, la suivante arrive vite.

## Etape 4

Contrat dans docs/mqtt-contract.md

## Etape 5 - palier A

Dans Git Bash:

chmod +x simulateur/capteur.sh

./simulateur/capteur.sh thermo-01

./simulateur/capteur.sh thermo-02

./simulateur/capteur.sh thermo-03

Check:

docker exec -it mosquitto mosquitto_sub -t "sensorhub/+/telemetry" -v

![alt text](image-2.png)

## Etape 5 palier B

Les 3 capteurs doivent tourner (palier A).

Abo status:
```bat
docker exec -it mosquitto mosquitto_sub -t "sensorhub/+/status" -v
```

Les 3 online arrivent direct (retenu).

Couper thermo-02:
```bat
docker exec mosquitto pkill -9 -f thermo-02
```
-> offline sur thermo-02.

Relancer `./capteur.sh thermo-02` -> online.

Ctrl+C sur un capteur: pas d'offline auto, coupure propre donc pas de testament.

![alt text](image-3.png)

## Etape 5 palier C

Git Bash:
```bash
cd simulateur
chmod +x superviseur.sh
./superviseur.sh 22
```

Message pourri (CMD):
```bat
docker exec -i mosquitto mosquitto_pub -t "sensorhub/thermo-01/telemetry" -m "{\"t\":\"21,5\"}"
```
Le superviseur doit ecrire ignore et continuer.

Reseau pas fiable: le broker accepte n'importe quoi donc faut checker cote appli. Une coupure peut perdre ou retarder des messages.
