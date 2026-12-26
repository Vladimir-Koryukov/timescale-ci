FROM mcr.microsoft.com/dotnet/sdk:8.0-alpine AS build
WORKDIR /src

COPY TimescaleWebApi/TimescaleWebApi.csproj TimescaleWebApi/
RUN dotnet restore TimescaleWebApi/TimescaleWebApi.csproj

COPY TimescaleWebApi/ TimescaleWebApi/
RUN dotnet publish TimescaleWebApi/TimescaleWebApi.csproj -c Release --no-restore -o /out

FROM mcr.microsoft.com/dotnet/aspnet:8.0-alpine
LABEL maintainer="Koriukov Vladimir"
ENV ENVIRONMENT=stage
WORKDIR /app

COPY --from=build /out/ .
USER app
EXPOSE 8080
ENTRYPOINT ["dotnet", "TimescaleWebApi.dll"]
