
restore:
	dotnet restore csharp_backend.csproj

build:
	dotnet build csharp_backend.csproj

run:
	dotnet run	-- \
	  -config.file=csharp_backend.yaml \
	  -log.level=info \
	  -log.flush.interval.ms=1000 \
	  -log.buffer.size=4kb \
	  -log.global.tags=server=DemoServer \
	  -http1.port=8091 \
	  -http2.port=8092 \
	  -cores=1 \
	  -max.concurent.request.per.core=100000 \
	  -metric.interval.ms=1000 \
	  -metric.push.addr="http://127.0.0.1:8428/api/v1/import/prometheus?extra_label=env=prod&extra_label=app=demo"

req:
	curl -X POST -H "Content-Type: application/json" -d '{}' "http://127.0.0.1:8091/flutter_admin_web/api/v1/get_global_configs" -v

req_add_menu:
	curl -X POST -H "Content-Type: application/json" -d '{}' "http://127.0.0.1:8091/flutter_admin_web/api/v1/add_menu" -v
