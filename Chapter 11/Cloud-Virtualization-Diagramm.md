# Cloud Virtualization Concept Diagram

```text
                           +---------------------------+
                           |       Cloud Provider      |
                           |   (Azure, AWS, GCP, etc.) |
                           +------------+--------------+
                                        |
                                        |
                     +------------------+------------------+
                     |     Virtual Network / VNet / VPC    |
                     |--------------------------------------|
                     | Subnet A       | Subnet B            |
                     | (Compute)      | (Management)        |
                     +--------+-------+--------+-------------+
                              |                |
                +-------------+---+      +----+--------------+
                | Virtual Machine |      | Bastion / Jump    |
                |  (Compute Node) |      | Host / IAP        |
                +--------+--------+      +---------+---------+
                         |                         |
                         |                         |
        +----------------+-------------------------+----------------+
        |                   Network Security Layer                 |
        |-----------------------------------------------------------|
        | NSG / Firewall Rules / Security Groups                    |
        | - Allow only required ports                               |
        | - IP restrictions (office IPs, VPN ranges)                |
        | - Zero Trust principles                                   |
        +------------------------------+-----------------------------+
                                       |
                                       |
                 +---------------------+---------------------+
                 |          Connection Options               |
                 |-------------------------------------------|
                 | 1. Private Access via VPN                 |
                 | 2. Bastion Service / Jump Host            |
                 | 3. Public IP (restricted, temporary)      |
                 +---------------------+---------------------+
                                       |
                                       |
                            +----------+-----------+
                            | Client / Administrator |
                            |   Laptop / On-Prem     |
                            +-------------------------+
