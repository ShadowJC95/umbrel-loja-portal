# Imagem da app de finanças para o umbrelOS (loja em deploy/umbrel-loja/).
# Não se compila aqui: o instalar-umbrel.ps1 publica a app no Windows e junta-a a este ficheiro num .tar,
# extrai-o no Umbrel para app-data/portal-financas/data/app, e a app da loja constrói a imagem a partir
# daí em cada arranque (fica em cache, só demora na primeira vez).
FROM mcr.microsoft.com/dotnet/aspnet:10.0

ENV ASPNETCORE_HTTP_PORTS=8080 \
    ASPNETCORE_ENVIRONMENT=Production \
    DOTNET_CLI_TELEMETRY_OPTOUT=1

WORKDIR /app
COPY app/ ./

EXPOSE 8080
ENTRYPOINT ["dotnet", "PortalFinancas.Server.dll"]
