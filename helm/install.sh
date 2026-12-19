cd bootstrap
rm -rf Chart.lock
rm -rf charts
helm dependency update
cd ..
helm upgrade --install bootstrap bootstrap
echo
sleep 20

cd persistent
rm -rf Chart.lock
rm -rf charts
helm dependency update
cd ..
helm upgrade --install persistent persistent
echo
sleep 20

cd app
rm -rf Chart.lock
rm -rf charts
helm dependency update
cd ..
helm upgrade --install app app
echo
sleep 20

helm list
