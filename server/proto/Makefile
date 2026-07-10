
generate_config:
	mkdir -p ../csharp_backend/src/generated/config/ && \
	hulu generate \
	  -src=config.proto \
	  -csharp_out=../csharp_backend/src/generated/config/

# make generate_api_login && make generate_api_menu && make generate_api_data_source && make generate_api_data_source_view

generate_api_login:
	mkdir -p ../csharp_backend/src/generated/api/login/ && \
	hulu generate \
	  -src=login.proto \
	  -csharp_out=../csharp_backend/src/generated/api/login/types/ \
	  -src.csharp_template.dir=../templates/QiWa.rpc/ \
	  -dst.csharp_template.out_dir=../csharp_backend/src/generated/api/login/rpc/ \
	  -no.csproj.file

generate_api_login_s_client:
	mkdir -p ../csharp_backend/src/generated/api/login/ && \
	hulu generate \
	  -src=login.proto \
	  -csharp_out=../csharp_backend/src/generated/api/login/types/ \
	  -src.csharp_template.dir=../templates/QiWa.client/ \
	  -dst.csharp_template.out_dir=../csharp_backend/src/generated/api/login/client/ \
	  -no.csproj.file

generate_api_menu:
	mkdir -p ../csharp_backend/src/generated/api/menu/ && \
	hulu generate \
	  -src=menu.proto \
	  -csharp_out=../csharp_backend/src/generated/api/menu/types/ \
	  -src.csharp_template.dir=../templates/QiWa.rpc/ \
	  -dst.csharp_template.out_dir=../csharp_backend/src/generated/api/menu/rpc/ \
	  -no.csproj.file

generate_api_data_source:
	mkdir -p ../csharp_backend/src/generated/api/data_source/ && \
	hulu generate \
	  -src=data_source.proto \
	  -csharp_out=../csharp_backend/src/generated/api/data_source/types/ \
	  -src.csharp_template.dir=../templates/QiWa.rpc/ \
	  -dst.csharp_template.out_dir=../csharp_backend/src/generated/api/data_source/rpc/ \
	  -no.csproj.file

generate_api_data_source_view:
	mkdir -p ../csharp_backend/src/generated/api/data_source_view/ && \
	hulu generate \
	  -src=data_source_view.proto \
	  -csharp_out=../csharp_backend/src/generated/api/data_source_view/types/ \
	  -src.csharp_template.dir=../templates/QiWa.rpc/ \
	  -dst.csharp_template.out_dir=../csharp_backend/src/generated/api/data_source_view/rpc/ \
	  -no.csproj.file

generate_api_user:
	mkdir -p ../csharp_backend/src/generated/api/user/ && \
	hulu generate \
	  -src=user.proto \
	  -csharp_out=../csharp_backend/src/generated/api/user/types/ \
	  -src.csharp_template.dir=../templates/QiWa.rpc/ \
	  -dst.csharp_template.out_dir=../csharp_backend/src/generated/api/user/rpc/ \
	  -no.csproj.file

add_package_login:
	cd ../csharp_backend/src/generated/api/login/ && \
	dotnet add package QiWa.framework --version 0.5.0 && \
	dotnet restore Login.csproj && \
	dotnet build ; rm -fdr ../csharp_backend/src/generated/api/login/bin/ ../csharp_backend/src/generated/api/login/obj/

add_package_menu:
	cd ../csharp_backend/src/generated/api/menu/ && \
	dotnet add package QiWa.framework --version 0.5.0 && \
	dotnet restore Menu.csproj && \
	dotnet build ; rm -fdr ../csharp_backend/src/generated/api/menu/bin/ ../csharp_backend/src/generated/api/menu/obj/


generate_dart:
	buf generate . --path login.proto && \
	buf generate . --path menu.proto && \
	buf generate . --path data_source.proto && \
	buf generate . --path data_source_view.proto && \
	buf generate . --path user.proto


all: generate generate_api generate_dart
	@echo "done"

stop:
	kill -term $(shell ps -e -o pid,args | grep -i "dotnet run" | grep -v "grep" | awk '{print $$1}')
	
install:
	dart pub global activate protoc_plugin
		