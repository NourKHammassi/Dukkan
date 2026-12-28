# ── Stage 1: Build ──────────────────────────────────────────
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy csproj files first (layer caching for restore)
COPY src/Dukkan.Domain/Dukkan.Domain.csproj           src/Dukkan.Domain/
COPY src/Dukkan.Application/Dukkan.Application.csproj src/Dukkan.Application/
COPY src/Dukkan.Infrastructure/Dukkan.Infrastructure.csproj src/Dukkan.Infrastructure/
COPY src/Dukkan.API/Dukkan.API.csproj                 src/Dukkan.API/

RUN dotnet restore src/Dukkan.API/Dukkan.API.csproj

# Copy source and publish
COPY src/ src/
RUN dotnet publish src/Dukkan.API/Dukkan.API.csproj \
    -c Release \
    -o /app/publish \
    --no-restore

# ── Stage 2: Runtime ───────────────────────────────────────
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app

# Non-root user for security
RUN adduser --disabled-password --no-create-home appuser
USER appuser

COPY --from=build /app/publish .

EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_ENVIRONMENT=Production

ENTRYPOINT ["dotnet", "Dukkan.API.dll"]