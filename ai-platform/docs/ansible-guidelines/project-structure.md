# Ansible Standard Module Layout:

[Project-Name]
├── Ansible/
│   ├── playbooks/
│   │   └── [resource-name]/
│   │       └── [playbook-name].yaml
│   ├── roles/
│   │   └── [resource-name]/
│   │       ├── tasks/
│   │       │   └── main.yaml
│   │       ├── templates/
│   │       │   └── [template-name].j2
│   │       └── defaults/
│   │           └── main.yaml
│   ├── inventory/
│   │   └── [environment]
│   └── requirements.txt                # Required: Ansible collections and Python dependencies
└── README.md                           # Required: Instructions for installing and running Ansible using a Python 3 virtual environment

# Example
ProjectX/
├── Ansible/
│   ├── playbooks/
│   │   ├── redis/
│   │   │   ├── provision-cluster.yaml
│   │   │   ├── configure-cluster.yaml
│   │   │   └── upgrade-cluster.yaml
│   │   │
│   │   └── vpn/
│   │       ├── provision-server.yaml
│   │       ├── configure-server.yaml
│   │       └── manage-clients.yaml
│   │
│   ├── roles/
│   │   ├── redis/
│   │   │   ├── tasks/
│   │   │   │   ├── main.yaml
│   │   │   │   ├── install.yaml
│   │   │   │   └── configure.yaml
│   │   │   ├── templates/
│   │   │   │   └── redis.conf.j2
│   │   │   ├── defaults/
│   │   │   │   └── main.yaml
│   │   │   ├── handlers/
│   │   │   │   └── main.yaml
│   │   │   └── vars/
│   │   │       └── main.yaml
│   │   │
│   │   └── vpn/
│   │       ├── tasks/
│   │       │   ├── main.yaml
│   │       │   ├── install.yaml
│   │       │   ├── configure.yaml
│   │       │   └── manage-clients.yaml
│   │       ├── templates/
│   │       │   └── wg0.conf.j2
│   │       ├── defaults/
│   │       │   └── main.yaml
│   │       ├── handlers/
│   │       │   └── main.yaml
│   │       └── vars/
│   │           └── main.yaml
│   │
│   ├── inventory/
│   │   ├── development/
│   │   │   ├── hosts.yaml
│   │   │   └── group_vars/
│   │   │       ├── kafka.yaml
│   │   │       ├── redis.yaml
│   │   │       └── vpn.yaml
│   │   │
│   │   ├── staging/
│   │   │   ├── hosts.yaml
│   │   │   └── group_vars/
│   │   │       ├── kafka.yaml
│   │   │       ├── redis.yaml
│   │   │       └── vpn.yaml
│   │   │
│   │   └── production/
│   │       ├── hosts.yaml
│   │       └── group_vars/
│   │           ├── kafka.yaml
│   │           ├── redis.yaml
│   │           └── vpn.yaml
│   │
│   ├── requirements.txt
│   └── ansible.cfg
│
└── README.md