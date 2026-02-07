# Deployment of ML Model with Apache Airflow DAG Pipeline, Docker, Kubernetes & Streamlit UI

Welcome to this beginner-friendly tutorial where we dive into the world of MLOps by building a complete Machine Learning pipeline! In this video, we walk you through creating an Apache Airflow pipeline to load, train, and evaluate a ML model, save it, and make predictions. Then, we deploy the model with a sleek Streamlit UI, containerize it with Docker, and scale it with Kubernetes. Perfect for anyone starting their MLOps journey! 🎓

**YouTube Link:** https://youtu.be/SrvhSMeMsio?si=WJcLwpapJsCMQSNJ

## Requirements

1. Apache Airflow
2. Python (3.8+)
3. Streamlit
4. Docker
5. DockerHub (optional, for pushing images)
6. Kubernetes (Minikube for local testing)
7. Kubectl

## Platform-Specific Notes

### macOS Users ⚠️
If you're running on macOS, you need to set special environment variables to prevent SIGSEGV (Segmentation Fault) errors when using scikit-learn with Airflow:

```sh
export no_proxy='*'
export PYTHONFAULTHANDLER=true
```

**Alternatively**, use the provided startup script:
```sh
./start_airflow.sh
```

These variables are required because macOS has issues with process forking when using certain Python libraries (scikit-learn, numpy) with Airflow's LocalExecutor.

---

## Set up Environment

### For Linux (Ubuntu/Debian):
```sh
sudo apt update && sudo apt upgrade -y
sudo apt install python3-pip python3-venv -y
```

### For macOS:
```sh
# Install Python 3 if not already installed
brew install python3
```

### Create Python Virtual Environment & Activate it
```sh
python -m venv venv
```
```sh
source venv/bin/activate
```

```sh
pip3 install apache-airflow flask_appbuilder apache-airflow-providers-fab streamlit scikit-learn pandas joblib 
```

## Set up Airflow
### Initialize the Airflow 
```sh
airflow version
```

### Set & Verify Airflow Home
```sh
export AIRFLOW_HOME=~/airflow
```
```sh
echo $AIRFLOW_HOME
```

### Confirm Existence of Airflow DB and Configuration File
```sh
ls -l ~/airflow
```

### Create an Admin User for Airflow Web UI
1. Replace "auth_manager = airflow.api_fastapi.auth.managers.simple.simple_auth_manager.SimpleAuthManager" in airflow.cfg file with "auth_manager=airflow.providers.fab.auth_manager.fab_auth_manager.FabAuthManager". 
2. Or you can comment the earlier variable.

```sh
vim ~/airflow/airflow.cfg
```

Create Airflow DAGS Directory
```sh
mkdir -p ~/airflow/dags
```

Make sure the DAG is in the Airflow DAGS Directory
```sh
cp iris_model_pipeline_dag.py ~/airflow/dags/
```
```sh
ls ~/airflow/dags/
```

### Start the Airflow Scheduler, API-Server, DB, Create Admin User (For Dev Environment)

#### For macOS:
```sh
# Using the provided script (recommended):
./start_airflow.sh

# Or manually:
export AIRFLOW_HOME=~/airflow
export no_proxy='*'
export PYTHONFAULTHANDLER=true
source venv/bin/activate
airflow standalone
```

#### For Linux:
```sh
export AIRFLOW_HOME=~/airflow
source venv/bin/activate
airflow standalone
```

On your browser: 
```sh
localhost:8080
```

Get Admin User Password: 
```sh
cat ~/airflow/simple_auth_manager_passwords.json.generated
```

### On Airflow UI

1. Look for the DAG Pipeline named: `iris_model_pipeline`
2. Toggle the switch to "ON" (if not already on)
3. Click the "Trigger DAG" button (the play icon) to start the run
4. Monitor the run (in the "Graph" or "Grid" view)

**Note:** If you encounter SIGSEGV errors on macOS, ensure you've set the environment variables mentioned above (`no_proxy='*'` and `PYTHONFAULTHANDLER=true`).

Once the DAG Pipeline run is successful, the model artifact and predictions will be saved to:

**In the DAG directory:**
```sh
ls ~/airflow/dags/models/
```

**In the project directory (automatically copied):**
```sh
ls models/
```

The trained model: `models/iris_logistic_model.pkl` (975 KB)
The predictions: `models/iris_predictions.csv`

### View Sample Predictions
```sh
cat models/iris_predictions.csv
```

**Expected output:**
```csv
Sample,Predicted_Class
Sample_1,setosa
Sample_2,virginica
```

### Sample Inputs Used in DAG
The DAG makes predictions on these sample measurements:
- Sample 1: `[5.1, 3.5, 1.4, 0.2]` → Setosa
- Sample 2: `[6.7, 3.0, 5.2, 2.3]` → Virginica

## Load Model & Make Prediction on on Streamlit UI
```sh
streamlit run app.py
```

## Build Docker Image of the Trained Model & Its Dependencies

**Important:** The model file is now located in the `models/` directory (relative to the project root), so no manual copying is needed!

```sh
docker build -t ml-airflow-streamlit-app .
```

**Note:** The Dockerfile copies the model from `./models/iris_logistic_model.pkl` to `/app/models/` inside the container.

### Create PAT and Log in to Your DockerHub Account
If it fails, go to your DockerHub account and create a Personal Access Token (PAT) - This will be your login password
```sh
docker login -u iquantc
```


### Try Docker Build Again
```sh
docker build -t ml-airflow-streamlit-app .
```

```sh
docker run -p 8501:8501 ml-airflow-streamlit-app
```

### On your browser - Use Network URL or LocalHost
```sh
http://172.17.0.2:8501
```

```sh
http://localhost:8501
```


## Tag Your Local Docker Image
```sh
docker tag ml-airflow-streamlit-app:latest iquantc/ml-airflow-streamlit-app:latest
```

## Push the Image to DockerHub
```sh
docker push iquantc/ml-airflow-streamlit-app:latest
```


## Deploy ML Model Docker Image to Kubernetes
Review manifest files

### Create Minikube cluster
```sh
minikube start --driver=docker
```

### Deploy the Kubernetes Manifest Files
Review the deployment manifest
```sh
kubectl apply -f deployment.yaml
```

### Check the Resources Created
```sh
kubectl get pods
```
```sh
kubectl get svc
```
```sh
minikube ip
```

### Open in Browser

```sh
http://<minikube-ip>:<NodePort>
```

## Clean up

```sh
minikube stop
```
```sh
minikube delete --all
```

---

## Troubleshooting

### SIGSEGV (Segmentation Fault) Errors on macOS

**Problem:** Tasks fail with SIGSEGV errors when running Airflow DAGs with scikit-learn on macOS.

**Solution:** Set the following environment variables before starting Airflow:
```sh
export no_proxy='*'
export PYTHONFAULTHANDLER=true
```

This is a known issue with macOS and process forking when using libraries like scikit-learn and numpy. The variables disable proxy checking and enable better error reporting.

### Airflow Tasks Failing Immediately

**Problem:** All tasks fail immediately without clear error messages.

**Possible causes:**
1. Missing environment variables on macOS
2. DAG file not in the correct directory
3. Missing dependencies

**Solution:**
```sh
# Check if DAG exists
ls ~/airflow/dags/iris_model_pipeline_dag.py

# Verify dependencies are installed
pip list | grep -E "airflow|scikit-learn|streamlit"

# On macOS, ensure env vars are set
echo $no_proxy $PYTHONFAULTHANDLER
```

### Model File Not Found

**Problem:** Streamlit app says "Model file not found"

**Solution:**
1. Ensure the Airflow DAG has run successfully
2. Check if the model exists:
   ```sh
   ls models/iris_logistic_model.pkl
   ```
3. If not, trigger the DAG again from the Airflow UI
4. The model is automatically created in `models/` after a successful DAG run

### Port Already in Use

**Problem:** Airflow or Streamlit can't start because port is already in use.

**Solution:**
```sh
# Find and kill process using port 8080 (Airflow)
lsof -ti:8080 | xargs kill -9

# Find and kill process using port 8501 (Streamlit)
lsof -ti:8501 | xargs kill -9
```

---

## Project Structure

```
.
├── app.py                          # Streamlit UI application
├── iris_model_pipeline_dag.py      # Airflow DAG definition
├── Dockerfile                      # Docker image definition
├── deployment.yaml                 # Kubernetes deployment manifest
├── requirements.txt                # Python dependencies
├── start_airflow.sh                # Airflow startup script (macOS-friendly)
├── .gitignore                      # Git ignore rules
├── models/                         # Generated model artifacts (git-ignored)
│   ├── iris_logistic_model.pkl     # Trained model (created after DAG run)
│   └── iris_predictions.csv        # Sample predictions (created after DAG run)
└── venv/                           # Python virtual environment (git-ignored)
```

---

## Key Improvements Made

1. **macOS Compatibility:** Added environment variables and startup script to prevent fork-related crashes
2. **Persistent Storage:** Changed model storage from `/tmp` to `models/` directory
3. **Better Error Handling:** Added error handling in Streamlit app for missing models
4. **Automated Setup:** Created `start_airflow.sh` script for easy Airflow startup
5. **Updated Documentation:** Platform-specific instructions for macOS and Linux

---

## Additional Resources

- [Apache Airflow Documentation](https://airflow.apache.org/docs/)
- [Streamlit Documentation](https://docs.streamlit.io/)
- [Scikit-learn Documentation](https://scikit-learn.org/stable/)
- [Docker Documentation](https://docs.docker.com/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
