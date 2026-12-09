# Contrat MQTT SensorHub

Gabarit: sensorhub/<id>/<type>
Abo mesures: sensorhub/+/telemetry
Lieu dans le payload (location).

## Tableau

| Topic | Sens | QoS | Retenu | Payload |
|-------|------|-----|--------|---------|
| sensorhub/<id>/telemetry | objet -> app | 0 | non | {"v":1,"ts":"2026-12-09T15:50:00Z","temperature":21.5,"humidity":48,"location":"serre"} |
| sensorhub/<id>/status | objet -> app | 1 | oui | online / offline |
| sensorhub/<id>/cmd | app -> objet | 1 | non | {"v":1,"ts":"2026-12-09T15:51:00Z","target":20} |
| sensorhub/<id>/ack | objet -> app | 1 | non | {"v":1,"ts":"2026-12-09T15:51:01Z","target":20,"ok":true} |

## Justification

- telemetry q0: mesures frequentes, perdre une ok
- status q1 + retenu: pour voir les capteurs des le demarrage
- cmd q1: faut que ça arrive, pas retenu sinon vieille commande
- ack q1: confirmer la cmd

## Verification

```bat
docker exec -it mosquitto mosquitto_sub -t "sensorhub/+/status" -v
docker exec -it mosquitto mosquitto_pub -t "sensorhub/thermo-01/status" -m "online" -q 1 -r
docker exec -it mosquitto mosquitto_pub -i thermo-01 -t "sensorhub/thermo-01/telemetry" -l --will-topic "sensorhub/thermo-01/status" --will-payload "offline" --will-qos 1 --will-retain
docker exec mosquitto pkill -9 -f thermo-01
```
