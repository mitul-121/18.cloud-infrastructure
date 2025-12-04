#!/bin/bash

global_num_machine=1
usage() {
    echo " Azure VM Provisioning Script"
    echo "Usage:"
    echo "  $0 create     - Provision VMs"
    echo "  $0 delete     - Delete provisioned VMs"
    echo "  $0 help       - Show usage menu"
    echo ""
    echo "VM Size Restrictions:"
    echo "  Allowed sizes: 3"
    echo ""
    exit 1
}

create_vms() {
    echo "How many VMs do you want to provision? (max 3)"
    read base_machine_number
    global_num_machine=$base_machine_number
    if [[ $base_machine_number -lt 1 || $base_machine_number -gt 3 ]]; then
        echo "Error: You can provision between 1 and 3 VMs only."
        exit 1
    fi

    ALLOWED_SIZES=("Standard_D2_v3" "Standard_D2_v4" "Standard_D2_v5")
    echo "Choose VM size allowed: (Standard_D2_v3,Standard_D2_v4,Standard_D2_v5)):"
    read VM_SIZE
    if [[ ! " ${ALLOWED_SIZES[@]} " =~ " ${VM_SIZE} " ]]; then
        echo "Error: Invalid VM size selected."
        exit 1
    fi

    az group create --name ca-devops6 --location polandcentral >/dev/null
    az vm create --resource-group ca-devops6 --name ca-test --image Ubuntu2404 --vnet-name ca-testVNET --generate-ssh-keys --size $VM_SIZE --count $base_machine_number
}
delete_vms() {
    echo "Deleting all provisioned VMs..."

    num_machine=1
    while [ $num_machine -le $global_num_machine ]; do
        az vm delete --resource-group ca-devops6 --name ca-test$num_machine --yes
        ((num_machine++))
    done

    echo "All VMs deleted."
}

case "$1" in
create)
    create_vms
    ;;
delete)
    delete_vms
    ;;
help | *)
    usage
    ;;
esac
