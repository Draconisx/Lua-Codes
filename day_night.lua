-- Day/Night system synced with server PC time (24h format)
-- Broadcasts time every 5 hours to all players.
--
-- Usage (TFS 1.x example):
--   1) Put this file in data/globalevents/scripts/day_night.lua
--   2) Add to data/globalevents/globalevents.xml:
--        <globalevent name="DayNightSync" interval="60000" script="day_night.lua" />
--
-- If your distribution uses a different API, adjust the setWorldLight function below.

local lastBroadcastHour = nil

local function getCurrentTime()
  return os.date("*t")
end

local function formatTime24(time)
  return string.format("%02d:%02d", time.hour, time.min)
end

local function isDaytime(hour)
  return hour >= 6 and hour < 18
end

local function setWorldLight(isDay)
  -- TFS 1.x: Game.setWorldLight({level = X, color = Y})
  if Game and Game.setWorldLight then
    if isDay then
      Game.setWorldLight({ level = 250, color = 215 })
    else
      Game.setWorldLight({ level = 40, color = 190 })
    end
  end
end

local function broadcastTime(time)
  local message = string.format(
    "Horario do servidor: %s (formato 24h)",
    formatTime24(time)
  )
  if Game and Game.broadcastMessage then
    Game.broadcastMessage(message, MESSAGE_STATUS_WARNING)
  elseif broadcastMessage then
    broadcastMessage(message)
  end
end

function onThink(interval)
  local now = getCurrentTime()

  setWorldLight(isDaytime(now.hour))

  if now.hour % 5 == 0 and now.min == 0 and lastBroadcastHour ~= now.hour then
    broadcastTime(now)
    lastBroadcastHour = now.hour
  end

  return true
end
