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
