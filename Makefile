DOCKER_RUNTIME=podman
K8S_NAMESPACE=integration
BASE_IMAGE=ibmwebmethods.azurecr.io/webmethods-microservicesruntime:11.1.0.7
IMAGE_NAME=obs-kafka-demo
IMAGE_TAG=1.0.0


# ════════════════════════════════════════════════════════════════════════
# IMAGE MANAGEMENT
# ════════════════════════════════════════════════════════════════════════

docker-login-whi:
	@echo ${WM_CR_PASSWORD} | $(DOCKER_RUNTIME) login ${WM_CR_SERVER} -u ${WM_CR_USERNAME} --password-stdin

docker-login-reg:
	@echo ${REG_CR_PASSWORD} | $(DOCKER_RUNTIME) login ${REG_CR_SERVER} -u ${REG_CR_USERNAME} --password-stdin

docker-build:
	@$(DOCKER_RUNTIME) build -t ${REG_CR_SERVER}/$(IMAGE_NAME):$(IMAGE_TAG) --platform=linux/amd64 --build-arg BASE_IMAGE=${BASE_IMAGE} --build-arg WPM_TOKEN=${WPM_TOKEN} .

docker-push-reg:
	$(DOCKER_RUNTIME) push ${REG_CR_SERVER}/$(IMAGE_NAME):$(IMAGE_TAG)

kube-deploy:
	kubectl apply -n ${K8S_NAMESPACE} -f ./resources/helm/secrets.yaml
	kubectl apply -n ${K8S_NAMESPACE} -f ./resources/helm/api-port-certificate.yaml
	helm upgrade --install msr webmethods/microservicesruntime --namespace ${K8S_NAMESPACE} -f ./resources/helm/msr-values.yaml