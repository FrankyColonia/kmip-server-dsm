# KMIP Server for Synology DSM (QNAP Edition)

This container implements a private KMIP server for Synology DSM to store the
Encryption Key Vault. By default, DSM offers you to store your vault on the same
hard drives where you have encrypted data, which is a big security risk, or to
store it on another Synology NAS somewhere online, which might not be convenient
for most setups. This KMIP server is very easy to use and can be started on a
QNAP TS-231K using Container Station, where you can have your own way to protect the
KMIP server itself.

The minimum version of Synology DSM that works properly with this KMIP server is
DSM 7.2-64570.

Latest Synology DSM which was checked to be compatible with this KMIP server is 
DSM 7.3.1-86003.

Based on [PyKMIP](https://github.com/OpenKMIP/PyKMIP) project.

## Installation

You will need a QNAP TS-231K with Container Station installed. This container does not pollute your system and only
touches files in the directory it was launched from.

1. Download or clone this repository to your QNAP
```
$ git clone https://github.com/rnurgaliyev/kmip-server-dsm
$ cd kmip-server-dsm
```

2. Review configuration file with your favorite text editor (important!)
```
$ vim ./config.sh
```

### Running on QNAP Container Station

1. In Container Station, create a new container from the docker-compose.yml file.
   - Go to Container Station > Create > Create Application
   - Select "Docker Compose" and upload the docker-compose.yml file
   - Set the volumes to map ./state and ./certs to persistent storage on your QNAP
   - Start the container

Alternatively, build and run manually if preferred.

## Where is my data stored?
All keys and certificates are stored in the `certs` directory, and the KMIP
database itself is stored in the `state` directory. Both directories are mounted
in the KMIP server container. You can stop and remove a running container, but
your certificates and data will not be lost. It is in your best interest to keep
this repository with these directories in a safe place, such as an encrypted
file system or RAM disk. You can always wipe the contents of these directories
and start from scratch if you have recovery keys for your NAS volumes.

## Synology DSM configuration
Shortly after the container is started for the first time, some SSL keys and
certificates in the `certs` directory. You will need to copy these files to your
NAS:

* client.key
* client.crt
* ca.crt

Connect to your DSM web interface and go to Control Panel -> Security ->
Certificate. Click `Add`, then `Add a new certificate`, enter `KMIP` in the
`Description` field, then `Import certificate`. Select the file `client.key` for
`Private Key`, `client.crt` for `Certificate` and `ca.crt` for `Intermediate
Certificate`. Then click on `Settings` and select the newly imported certificate
for `KMIP`.

Switch to the 'KMIP' tab and configure the 'Remote Key Client'. Hostname is the
address of this KMIP server, port is 5696, and select the `ca.crt` file again
for `Certificate Authority`.

You should now have a fully functional remote Encryption Key Vault.

## Troubleshooting

On DSM side:
1. Connect to your NAS via SSH
2. Check logs of kmip service:
```
$ sudo journalctl -u kmip.service -ef
```

On KMIP server side:
1. check logs of the container in Container Station

## Tips for QNAP Setup

On QNAP, ensure that the `state` and `certs` directories are stored on persistent, preferably encrypted storage. QNAP Storage & Snapshots allows you to create encrypted shared folders.

For security, consider enabling 2-step verification and regular backups of the KMIP data.

## Disclaimer

Everything in this repository is provided to you "as is". I am not affiliated
with Synology or the PyKMIP project. I take no responsibility for lost data or
security issues.