FROM mcr.microsoft.com/dotnet/sdk:11.0 AS dotnet11

FROM mcr.microsoft.com/dotnet/sdk:10.0

# Keep .NET 10 as the default for xNose, but make .NET 11 available to
# MSBuildWorkspace when the scanned repository pins that SDK in global.json.
COPY --from=dotnet11 /usr/share/dotnet/ /usr/share/dotnet/

WORKDIR /app

ADD https://github.com/consulthunter/xnose-next.git#main .

RUN dotnet restore XNoseNext.Tool/XNoseNext.Tool.csproj
RUN dotnet build XNoseNext.Tool/XNoseNext.Tool.csproj -c Release --no-restore

COPY entrypoint.sh /usr/local/bin/xnose-entrypoint
RUN chmod +x /usr/local/bin/xnose-entrypoint

ENTRYPOINT ["/usr/local/bin/xnose-entrypoint"]
