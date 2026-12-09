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
