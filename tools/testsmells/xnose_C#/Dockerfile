FROM mcr.microsoft.com/dotnet/sdk:10.0

WORKDIR /app

ADD https://github.com/consulthunter/xnose-next.git#main .

RUN dotnet restore XNoseNext.Tool/XNoseNext.Tool.csproj
RUN dotnet build XNoseNext.Tool/XNoseNext.Tool.csproj -c Release --no-restore

ENTRYPOINT ["dotnet", "run", "--no-build", "-c", "Release", "--project", "XNoseNext.Tool/XNoseNext.Tool.csproj", "--", "detect-test-smells", "-s"]
