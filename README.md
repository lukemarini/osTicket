## Self-Hosted IT Help Desk — osTicket on Docker

A fully self-hosted IT ticketing system deployed on a Linux virtual machine. Built to practice server administration, containerization, and support ticketing workflows.

## Overview

This project deploys osTicket, an open-source help desk platform, on an Ubuntu Server VM using Docker. The goal was to simulate a realistic small-business IT support environment with an end-user facing ticket portal, a staff control panel for managing and resolving tickets, and the underlying infrastructure (networking, containerization, database) that a real deployment would require.

## Architecture

```mermaid
flowchart TD
    A["Windows Host<br/>Browser / SSH client"] -- "Bridged network (LAN IP)" --> B
    subgraph B["Ubuntu Server 24.04 VM (VirtualBox)"]
        direction TB
        subgraph Docker["Docker Engine"]
            direction LR
            C["osticket-app<br/>Custom PHP 8.2 + Apache<br/>(built from Dockerfile)"] <--> D["osticket-db<br/>MariaDB 10.6"]
        end
    end
    C -- "Port 8080" --> E["Client Portal +<br/>Staff Control Panel"]
```

## Tech Stack

- Ubuntu Server 24.04 LTS: VM operating system
- VirtualBox: virtualization, bridged networking 
- Docker & Docker Compose: multi-container orchestration
- Custom Dockerfile: PHP 8.2 + Apache image
- MariaDB 10.6: database backend
- osTicket: open-source help desk / ticketing application
- SSH: remote administration

## What I Configured

- Set up an Ubuntu Server VM with bridged networking
- Configured SSH remote access with OpenSSH server 
- Installed and configured Docker Engine on the VM
- Wrote a custom Dockerfile to build a PHP 8.2 + Apache image with the required extensions and osTicket pulled directly from its official GitHub release
- Wrote a docker-compose.yml orchestrating the app container and a MariaDB container on a shared network
- Ran osTicket's web-based installer to configure the database connection, admin account, and help desk settings
- Diagnosed and resolved deployment issues

## Problems I Ran Into and How I Fixed Them

1. Docker Hub image 
- My original plan relied on a pre-built osTicket Docker image (tiredofit/osticket). The pull failed with pull access denied. I found the GitHub repo had been archived and its image removed from Docker Hub entirely. I switched to a different community image, then finally I decided to build my own image from a Dockerfile instead

2. PHP version incompatibility 
- The first image I built used PHP 8.1, but osTicket's installer requires PHP 8.2+. I updated the Dockerfile's base image and rebuilt

3. Silent PHP fatal error
- The install form submission failed with a generic 500 error and no details. The default PHP configuration in the base image had error logging disabled. I created a custom php.ini override (display_errors, log_errors, error_log directed to stderr) and mounted it into the container via Docker Compose, which showed the actual fatal error in the container logs

4. Database authentication failure after credential changes 
- Once error logging was working, I found the error: Access denied for user 'osticket'@'...' (using password: YES). The cause was that MariaDB only initializes its user/database/password on the first ever startup with an empty data volume. Earlier failed attempts had already created that volume with different credentials, so later changes to the Compose file's environment variables were ignored. The fix was docker compose down -v to remove the stale volume, then a re-initialization with the correct credentials

## Skills Demonstrated

- Linux server provisioning and remote administration via SSH
- Docker containerization: writing a Dockerfile from scratch, multi-container orchestration with Compose
- Debugging methodology: moving from a generic error to a root cause by enabling proper logging
- Understanding of Docker volume persistence and its effect on stateful services like databases
- Networking fundamentals: bridged adapters, LAN IP addressing, port mapping

## Notes

This is a personal lab project for learning and portfolio purposes. Configuration details such as passwords, IP addresses, and the full Compose file are intentionally not included here since they contain environment-specific values.
