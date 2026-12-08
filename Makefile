.PHONY: build run docker-build package-lambda clean

component = notification

build:
	pip install -r requirements.txt

run:
	python app.py

docker-build:
	docker build -t 633788536644.dkr.ecr.us-east-1.amazonaws.com/$(component) .
	docker push 633788536644.dkr.ecr.us-east-1.amazonaws.com/$(component)

package-lambda:
	mkdir -p dist
	pip install -r requirements.txt -t dist/
	cp app.py lambda_handler.py dist/
	cd dist && zip -r ../notification-lambda.zip .
	rm -rf dist

clean:
	rm -f notification-lambda.zip
	rm -rf dist
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true

helm-install:
	helm repo add roboshop s3://rdb90-helm/ --force-update
	helm repo update
	helm upgrade -i $(component) roboshop/roboshop -f helm/$(env).yaml
