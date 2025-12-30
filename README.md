# Laboratorio DevOps: Infraestructura Efímera en Azure con Terraform y Ansible

Este proyecto despliega un clúster de Kubernetes (AKS) en Azure utilizando un enfoque de **Infraestructura como Código (IaC)** y automatiza el despliegue de **Grafana** para monitoreo.

## 🚀 Objetivos del Proyecto
- Gestionar infraestructura con un presupuesto limitado ($10.000 CLP).
- Implementar el ciclo de vida completo: `Plan -> Apply -> Destroy`.
- Automatizar aplicaciones con Ansible y Helm.

## 🛠️ Tecnologías Utilizadas
- **Terraform**: Proveedor de infraestructura.
- **Azure AKS**: Servicio de Kubernetes administrado.
- **Ansible**: Orquestación del despliegue de aplicaciones.
- **Helm**: Gestor de paquetes para Kubernetes.
- **Fedora Linux**: Entorno de desarrollo local.

## 📋 Requisitos Previos
1. Azure CLI instalado y configurado.
2. Terraform >= 1.0.
3. Ansible con la colección `kubernetes.core`.
4. Helm instalado localmente.

## 🔧 Configuración y Despliegue

### 1. Infraestructura (Terraform)
Se utiliza una VM tamaño `Standard_B2s_v2` en la región `westus2` para optimizar costos y disponibilidad.

```bash
# Inicializar y aplicar
terraform init
terraform plan
terraform apply -auto-approve  


## al finalizar la sesion de practica eliminar para no incurrir en gastos

terraform destroy -auto-approve


### 2. Conexión al Clúster, ejecutar dentro del directorio Terraform del proyecto
Una vez creado el clúster, actualizamos las credenciales locales:

Bash
az aks get-credentials --resource-group rg-practica-devops --name aks-devops-lab --overwrite

### 3. creacion de recurusos del Stack de Grafana + prometheus y despliegue (Ansible)
El playbook automatiza la adición del repo Helm e instala Grafana con un Service tipo LoadBalancer.

kubectl apply --server-side -f https://raw.githubusercontent.com/prometheus-operator/prometheus-operator/main/example/prometheus-operator-crd/monitoring.coreos.com_alertmanagerconfigs.yaml
kubectl apply --server-side -f https://raw.githubusercontent.com/prometheus-operator/prometheus-operator/main/example/prometheus-operator-crd/monitoring.coreos.com_alertmanagers.yaml
kubectl apply --server-side -f https://raw.githubusercontent.com/prometheus-operator/prometheus-operator/main/example/prometheus-operator-crd/monitoring.coreos.com_podmonitors.yaml
kubectl apply --server-side -f https://raw.githubusercontent.com/prometheus-operator/prometheus-operator/main/example/prometheus-operator-crd/monitoring.coreos.com_probes.yaml
kubectl apply --server-side -f https://raw.githubusercontent.com/prometheus-operator/prometheus-operator/main/example/prometheus-operator-crd/monitoring.coreos.com_prometheusagents.yaml
kubectl apply --server-side -f https://raw.githubusercontent.com/prometheus-operator/prometheus-operator/main/example/prometheus-operator-crd/monitoring.coreos.com_prometheuses.yaml
kubectl apply --server-side -f https://raw.githubusercontent.com/prometheus-operator/prometheus-operator/main/example/prometheus-operator-crd/monitoring.coreos.com_prometheusrules.yaml
kubectl apply --server-side -f https://raw.githubusercontent.com/prometheus-operator/prometheus-operator/main/example/prometheus-operator-crd/monitoring.coreos.com_servicemonitors.yaml
kubectl apply --server-side -f https://raw.githubusercontent.com/prometheus-operator/prometheus-operator/main/example/prometheus-operator-crd/monitoring.coreos.com_thanosrulers.yaml


# despliegue de grafana
Bash
ansible-playbook ansible/setup-monitoring.yml



###obtener la ip plublica de grafana
Bash
kubectl get svc -n monitoring -o wide

### 2. Cómo obtener la Contraseña ADMIN real
El secreto ya no se llama "monitoring", el stack le pone un nombre más largo y vive en el namespace monitoring. Ejecuta este comando exacto:

Bash
kubectl get secret -n monitoring monitoring-grafana -o jsonpath="{.data.admin-password}" | base64 --decode ; echo


# existen 2 opciones para hacer el deploy de kuma
### 1. Despliegue de kuma uptime (Ansible)

ansible-playbook deploy-apps.yml

# ver estado el del pod
kubectl get pods -n apps
# ver si el disco esta atachado al pod
kubectl get pvc -n apps
### saber la ip de Kuma
kubectl get svc -n apps
#ver la ip del aplicativo
kubectl get svc -n apps uptime-kuma-service




