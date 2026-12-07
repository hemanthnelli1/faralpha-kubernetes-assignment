# FarAlpha â€“ Kubernetes Deployment Assignment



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

â”œâ”€â”€ app.py

â”œâ”€â”€ Dockerfile

â”œâ”€â”€ requirements.txt

â”œâ”€â”€ .gitignore

â”œâ”€â”€ .dockerignore

â”œâ”€â”€ README.md

â”œâ”€â”€ k8s/

â”‚   â”œâ”€â”€ flask-deployment.yaml

â”‚   â”œâ”€â”€ flask-service.yaml

â”‚   â”œâ”€â”€ flask-hpa.yaml

â”‚   â”œâ”€â”€ mongodb-statefulset.yaml

â”‚   â”œâ”€â”€ mongodb-service.yaml

â”‚   â”œâ”€â”€ mongodb-init.yaml

â”‚   â”œâ”€â”€ mongodb-pv.yaml

â”‚   â””â”€â”€ mongodb-pvc.yaml

â”œâ”€â”€ scripts/

â”‚   â”œâ”€â”€ deploy.ps1

â”‚   â””â”€â”€ verify.ps1

â”œâ”€â”€ tests/

â”‚   â””â”€â”€ test\_api.py

â””â”€â”€ screenshots/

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

powershell -ExecutionPolicy Bypass -File .\\scripts\\deploy.ps1

```



The script is designed to start Minikube, enable Metrics Server, build the application image, generate MongoDB credentials when required and deploy the Kubernetes resources.



Verify the deployment:



```powershell

powershell -ExecutionPolicy Bypass -File .\\scripts\\verify.ps1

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
