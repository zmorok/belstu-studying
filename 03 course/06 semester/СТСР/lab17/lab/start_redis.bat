@echo off
setlocal

set CONTAINER_NAME=redis-free
set REDIS_VOLUME=redis-volume
set REDIS_USER=zmorok
set REDIS_USER_PASSWORD=Zmorok1234

docker rm -f %CONTAINER_NAME% 2>NUL

docker run -d ^
  --name %CONTAINER_NAME% ^
  --restart unless-stopped ^
  -p 127.0.0.1:6379:6379 ^
  -p 127.0.0.1:8001:8001 ^
  -v %REDIS_VOLUME%:/data ^
  --env REDIS_USER=%REDIS_USER% ^
  --env REDIS_USER_PASSWORD=%REDIS_USER_PASSWORD% ^
  --env REDIS_ARGS="--appendonly yes --appendfsync everysec --user default off --user %REDIS_USER% on ^>%REDIS_USER_PASSWORD% ~* +@all" ^
  --cpus="0.50" ^
  --memory="512m" ^
  --memory-reservation="256m" ^
  --health-cmd="redis-cli --user %REDIS_USER% -a %REDIS_USER_PASSWORD% ping" ^
  --health-interval=30s ^
  --health-timeout=10s ^
  --health-retries=5 ^
  redis/redis-stack:latest

echo.
echo Redis Stack started.
echo Redis: localhost:6379
echo RedisInsight: http://localhost:8001
echo User: %REDIS_USER%

endlocal
pause