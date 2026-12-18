#!/bin/bash
# $1 is the username
#
docker login

cd api
docker build -t $1/api
docker push $1/api
echo "Imagen del API creada y pusheada"
echo


cd ../c-app
docker build -t $1/capp
docker push $1/capp
echo "Imagen del app C creada y pusheada"
echo

