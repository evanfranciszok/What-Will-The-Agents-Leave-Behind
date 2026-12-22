FROM mcr.microsoft.com/dotnet/sdk:10.0

WORKDIR /app

ADD https://github.com/consulthunter/xnose-next.git#main .

RUN dotnet restore XNoseNext.Tool/XNoseNext.Tool.csproj
RUN dotnet build XNoseNext.Tool/XNoseNext.Tool.csproj -c Release --no-restore

COPY entrypoint.sh /usr/local/bin/xnose-entrypoint
RUN chmod +x /usr/local/bin/xnose-entrypoint

ENTRYPOINT ["/usr/local/bin/xnose-entrypoint"]
