SCLAB HA
===================

> Korean version: [README-ko.md](README-ko.md)

## Description

This is an example of an HA configuration.<br />
You can install it on two Ubuntu servers.<br />
In this example, all services are installed on server 1, and 10 instances of the webapp are set up on server 2.<br />
In a real production environment, it is recommended to set up services like MongoDB, Redis, and Qdrant as Managed Services, but you can also manage and use them directly.<br />
This example does not include a LoadBalancer. Please set up a LoadBalancer in front, such as an ALB, ELB, or an L4 switch server.

## Port numbers for Firewall
| Port  | Service             |
|-------|---------------------|
| 22    | SSH                 |
| 80    | HTTP                |
| 443   | HTTPS               |
| 27017 | MongoDB             |
| 6379  | Redis               |
| 6333  | Qdrant              |
| 8883  | MQTT                |
| 8888  | MQTT over WebSocket |
| 7890  | SCLAB Agent (HTTPS) |
| 2049  | NFS                 |

> **Security:** MongoDB (27017), Redis (6379), Qdrant (6333) and NFS (2049) are for the other HA servers only. Allow them in the firewall **only from the slave/master server IPs**, never from the internet or the whole LAN. These services are plain-text; the passwords in `common.env` / `docker-compose.yml` must be changed from the `changeThis...` defaults before use.

## Installation

- [Master](./master/README.md)
- [Slave](./slave/README.md)

## System diagram

![System Diagram HA](./HA.png)

## License

Copyright (c) 2024 SCLAB All rights reserved.
