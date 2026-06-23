
generate_config:
	mkdir -p ../csharp_backend/src/generated/config/ && \
	hulu generate \
	  -src=config.proto \
	  -csharp_out=../csharp_backend/src/generated/config/

generate_api_login:
	mkdir -p ../csharp_backend/src/generated/api/login/ && \
	hulu generate \
	  -src=login.proto \
	  -csharp_out=../csharp_backend/src/generated/api/login/ \
	  -src.csharp_template.dir=../templates/QiWa.rpc/ \
	  -dst.csharp_template.out_dir=../csharp_backend/src/generated/api/login/

add_package:
	cd ../csharp_backend/src/generated/api/login/ && \
	dotnet add package QiWa.framework --version 0.5.0 && \
	dotnet restore Login.csproj && \
	dotnet build

generate_dart:
	buf generate . --path login.proto

all: generate generate_api generate_dart
	@echo "done"
