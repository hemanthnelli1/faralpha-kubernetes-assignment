# FarAlpha – Kubernetes Deployment Assignment



## Project Overview



A containerized Flask REST API integrated with MongoDB and deployed on Kubernetes using Minikube. The project demonstrates containerization, persistent storage, database authentication, resource management, horizontal autoscaling, health monitoring and automated testing.



## Architecture



```mermaid

flowchart TD

    U[Client / Browser] --> S[NodePort Service - 30080]

    S --> F1[Flask Pod 1]

    S --> F2[Flask Pod 2]

    S --> F3[Additional Flask Pods]

    F1 --> M[MongoDB ClusterIP Service]

    F2 --> M

    F3 --> M

    M --> DB[MongoDB StatefulSet]

    DB --> PVC[Persistent Volume Claim]

    PVC --> PV[2Gi Persistent Volume]

    SEC[Kubernetes Secret] --> F1

    SEC --> F2

    SEC --> F3

    SEC --> DB

    MS[Metrics Server] --> HPA[Horizontal Pod Autoscaler]

    HPA --> D[Flask Deployment - 2 to 5 Replicas]

    D --> F1

    D --> F2

    D --> F3

```



## Technology Stack



- Python 3.11

- Flask

- Gunicorn

- MongoDB 7.0

- Docker

- Kubernetes

- Minikube

- Kubernetes Metrics Server

- PowerShell

- Python unittest



## Project Structure



```text

faralpha-kubernetes-assignment/

├── app.py

├── Dockerfile

├── requirements.txt

├── .gitignore

├── .dockerignore

├── README.md

├── k8s/

│   ├── flask-deployment.yaml

│   ├── flask-service.yaml

│   ├── flask-hpa.yaml

│   ├── mongodb-statefulset.yaml

│   ├── mongodb-service.yaml

│   ├── mongodb-init.yaml

│   ├── mongodb-pv.yaml

│   └── mongodb-pvc.yaml

├── scripts/

│   ├── deploy.ps1

│   └── verify.ps1

├── tests/

│   └── test_api.py

└── screenshots/

```



## Prerequisites



- Docker

- Minikube

- kubectl

- Python 3.11

- Windows PowerShell

- Git



## Deployment Instructions



Open PowerShell from the project root directory.



Execute the deployment script:



```powershell

powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1

```



The script is designed to start Minikube, enable Metrics Server, build the application image, generate MongoDB credentials when required and deploy the Kubernetes resources.



Verify the deployment:



```powershell

powershell -ExecutionPolicy Bypass -File .\scripts\verify.ps1

```



Access the application:



```powershell

kubectl port-forward svc/flask-service 8080:5000

```



Open http://localhost:8080 in a browser.



## API Endpoints



| Method | Endpoint | Description |
|---|---|---|
| GET | / | Welcome message and current timestamp |
| GET | /data | Retrieve stored records |
| POST | /data | Insert a JSON record |
| GET | /health | Application health check |
| GET | /ready | MongoDB connectivity check |



### Insert Data



```powershell

Invoke-RestMethod -Uri http://localhost:8080/data `

    -Method Post `

    -ContentType "application/json" `

    -Body '{"project":"FarAlpha","status":"verified"}'

```



### Retrieve Data



```powershell

Invoke-RestMethod -Uri http://localhost:8080/data

```



### Health and Readiness



```powershell

Invoke-RestMethod http://localhost:8080/health

Invoke-RestMethod http://localhost:8080/ready

```



## Kubernetes Resource Configuration



| Resource | Flask | MongoDB |
|---|---|---|
| CPU Request | 200m | 200m |
| CPU Limit | 500m | 500m |
| Memory Request | 250M | 250M |
| Memory Limit | 500M | 500M |
| Initial Replicas | 2 | 1 |



## Horizontal Pod Autoscaling



The Flask application uses Kubernetes Horizontal Pod Autoscaler with the following configuration:



- Minimum replicas: 2

- Maximum replicas: 5

- Target CPU utilization: 70%



During load testing, CPU utilization reached approximately 190%, and the deployment automatically scaled from 2 to 5 replicas. After removing the load, the deployment returned to 2 replicas.



```powershell

kubectl get hpa

kubectl get hpa -w

kubectl top pods

```



## MongoDB Persistence



MongoDB is deployed as a StatefulSet with a 2Gi Persistent Volume and Persistent Volume Claim.



- Access mode: ReadWriteOnce

- Reclaim policy: Retain

- Storage class: manual



Persistence was verified by inserting a record, deleting the MongoDB pod, waiting for its recreation and retrieving the same record successfully.



## Security Implementation



- Flask container runs as a non-root user.

- Privilege escalation is disabled for Flask.

- Linux capabilities are dropped for Flask.

- Automatic service account token mounting is disabled for Flask.

- MongoDB authentication is enabled.

- Application database user has restricted readWrite permissions.

- Database credentials are managed using Kubernetes Secrets.

- MongoDB is exposed through an internal ClusterIP service.

- Local credential files are excluded from Git.

- Gunicorn is used instead of the Flask development server for container execution.



## Automated Testing



Install the Python dependencies:



```powershell

python -m pip install -r requirements.txt

```



Run the unit tests:



```powershell

python -m unittest discover -s tests -v

```



All seven automated API tests passed.



| Test | Result |
|---|---|
| Home endpoint | PASS |
| Health endpoint | PASS |
| Readiness endpoint | PASS |
| Data insertion | PASS |
| Data retrieval | PASS |
| Invalid JSON validation | PASS |
| Database failure handling | PASS |



Database operations are mocked during unit testing. Integration and persistence testing were performed separately against the running Kubernetes deployment.



## Final Cluster Verification



- Kubernetes node: Ready

- Flask deployment: 2/2 replicas available

- MongoDB StatefulSet: 1/1 replica available

- Pod restarts: 0 at final verification

- Persistent Volume and Claim: Bound

- Horizontal Pod Autoscaler: Operational

- Metrics Server: Operational



## Screenshots and Evidence



The screenshots directory contains implementation and testing evidence covering:



- Kubernetes cluster initialization

- Local API testing

- Docker image creation

- Persistent storage configuration

- MongoDB StatefulSet

- Flask deployment

- Kubernetes API testing

- Browser access

- Database persistence and recovery

- Security verification

- Autoscaling under load

- HPA scaling events

- Automatic scale-down

- Final cluster verification

- Automated API tests

- Cluster verification script



## Limitations and Production Considerations



This project is designed for a local, single-node Minikube environment.



For production deployment, additional improvements would include managed persistent storage, TLS, application-level authentication, network policies, external secret management, database backups and centralized monitoring.



The automated deployment script should be validated on a fresh Minikube environment before relying on it for unattended deployment. Existing MongoDB credentials must be preserved when reusing initialized persistent storage.



## Conclusion



The project demonstrates a functional Kubernetes-based Flask and MongoDB application with persistent storage, database authentication, resource management, health checks, horizontal autoscaling and automated API testing.



## Author



**Nelli Hemanth**



Portfolio: https://hemanthnelli.vercel.app/

## Docker Image Build and Registry Push

To build and publish the image to Docker Hub:

```powershell
docker build -t faralpha-flask:v1 .
docker login
docker tag faralpha-flask:v1 YOUR_DOCKERHUB_USERNAME/faralpha-flask:v1
docker push YOUR_DOCKERHUB_USERNAME/faralpha-flask:v1
```

Replace YOUR_DOCKERHUB_USERNAME with your Docker Hub username.
For registry-based deployment, update the image field in
k8s/flask-deployment.yaml accordingly.

The tested local deployment uses Minikube's image build
functionality without requiring an external registry.
Registry publishing instructions are provided but were not executed.

## Kubernetes DNS Resolution

CoreDNS provides internal DNS-based service discovery in Kubernetes.

The Flask application connects to MongoDB using the service
hostname mongodb on port 27017.

The fully qualified service DNS name in the default namespace is:

mongodb.default.svc.cluster.local

Kubernetes resolves this hostname to the MongoDB Service IP.
Using a Service instead of hardcoded pod IP addresses ensures
connectivity even when MongoDB pods are recreated.

Internal DNS resolution was verified from the Flask container.

## Resource Requests and Limits Explained

Resource requests determine the resources Kubernetes considers
when scheduling containers onto nodes.

Both Flask and MongoDB request 200m CPU and 250M memory.

Resource limits restrict maximum container resource consumption.
Both containers have limits of 500m CPU and 500M memory.

CPU usage above the limit can result in throttling.
Exceeding the memory limit can result in an OOMKilled container.

The HPA calculates CPU utilization relative to CPU requests.
A 70% target with a 200m CPU request corresponds to an average
CPU usage of approximately 140m per Flask pod.

## Design Choices and Alternatives

- Deployment for Flask: The application is stateless and supports horizontal replication.
- StatefulSet for MongoDB: Provides stable pod identity for the database workload.
- NodePort for Flask: Enables local access without requiring a cloud load balancer.
- ClusterIP for MongoDB: Keeps database access internal to the cluster.
- Headless Service: Supports stable StatefulSet network identity.
- Static PV and PVC: Simple persistent storage suitable for single-node Minikube.
- Kubernetes Secrets: Avoid hardcoding database credentials in application code.
- Dedicated database user: Restricts application permissions instead of using root credentials.
- Gunicorn: Provides a WSGI server suitable for container execution.
- HPA: Automatically adjusts replicas instead of requiring manual scaling.

For production, dynamically provisioned storage, managed databases,
Ingress, TLS and external secret management would be considered.

## Python Virtual Environment

A Python virtual environment isolates project dependencies,
prevents package version conflicts and makes development
environments easier to reproduce.

## Autoscaling Test Method and Results

Traffic was generated from a BusyBox pod using 30 concurrent
wget request loops targeting the Flask Service.

The HPA was monitored using kubectl get hpa, kubectl top pods
and Kubernetes scaling events.

| Stage | Observed Result |
|---|---|
| Initial replicas | 2 |
| CPU target | 70% |
| Observed CPU utilization under load | Approximately 190% |
| Scale-up | 2 to 4 to 5 replicas |
| Scale-down after removing load | 5 to 4 to 2 replicas |
| Final CPU utilization | 1% |
| Final pod restarts | 0 |

The final test was performed using the specified CPU and memory
requests and limits.

## Testing Issues and Resolutions

The initial readiness unit test failed because the database
client was not mocked correctly. The mock was corrected and
all seven automated API tests passed.

Database persistence was verified by inserting data, recreating
the MongoDB pod and retrieving the previously stored record.

## Screenshot Evidence

### Kubernetes Deployment

![Kubernetes Deployment](screenshots/06-kubernetes-deployment.png)

### API Testing

![API Testing](screenshots/07-kubernetes-api-testing.png)

### Browser Access

![Browser Access](screenshots/08-browser-access.png)

### MongoDB Persistence and Recovery

![Persistence Recovery](screenshots/09-persistence-recovery.png)

### HPA Scale-Up

![HPA Scale Up](screenshots/15-final-hpa-scale-up.png)

### HPA Scaling Events

![HPA Events](screenshots/16-final-hpa-events.png)

### HPA Scale-Down

![HPA Scale Down](screenshots/17-final-hpa-scale-down.png)

### Final Cluster Verification

![Final Cluster Verification](screenshots/18-final-cluster-verification.png)


## Additional Testing Evidence


### 01 cluster ready

![01 cluster ready](screenshots/01-cluster-ready.png)


### 02 local api testing

![02 local api testing](screenshots/02-local-api-testing.png)


### 03 docker image

![03 docker image](screenshots/03-docker-image.png)


### 04 storage and services

![04 storage and services](screenshots/04-storage-and-services.png)


### 05 mongodb statefulset

![05 mongodb statefulset](screenshots/05-mongodb-statefulset.png)


### 10 security verification

![10 security verification](screenshots/10-security-verification.png)


### 11 autoscaling under load

![11 autoscaling under load](screenshots/11-autoscaling-under-load.png)


### 12 hpa scaling events

![12 hpa scaling events](screenshots/12-hpa-scaling-events.png)


### 13 autoscaling scale down

![13 autoscaling scale down](screenshots/13-autoscaling-scale-down.png)


### 14 final verification

![14 final verification](screenshots/14-final-verification.png)


### 19 automated api tests

![19 automated api tests](screenshots/19-automated-api-tests.png)


### 20 cluster verification script

![20 cluster verification script](screenshots/20-cluster-verification-script.png)

