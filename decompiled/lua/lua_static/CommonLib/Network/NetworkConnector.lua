NetworkConnector = class("NetworkConnector")

NetworkConnector.EventType = {
    CONNECT_SUCCESS = 0,    -- 链接服务器成功
    CONNECT_FAILED = 1,     -- 链接服务器失败
    CONNECT_LOST = 2,       -- 链接丢失
    LOGIN = 3,              -- 登陆成功
    LOGOUT = 4,             -- 登出
    PUBLIC_MSG = 5,         -- 公共消息
    EXTENSION_RESPONSE = 6, -- 服务器返回数据
    PINGPONG = 7,           -- 心跳
    LOGIN_ERROR = 8         -- 登陆失败
}

function NetworkConnector:ctor(ip, port)
    self.ip = ip
    self.port = port
    self.pingPongInterval = 3
    self.reconnectDelay = 5
    self.allowReconnect = true
    self.serverController = ServerController:new()
    self.serverController:setEventCallback(function(_serverController, eventType, params)
        self:innerDataCallback(_serverController, eventType, params)
    end)

    self.msgCallback = {}
end

function NetworkConnector:destroy()
    if self.serverController then
        self:stopSendingPingPong()
        self.serverController:destroy()
        self.serverController = nil
    end
end

function NetworkConnector:startSendingPingPong()
    self.sendedPingPong = 0
    self.receivedPingPong = 0

    self.pingPongEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function()
        if self.sendedPingPong - self.receivedPingPong > 3 then
            -- 连续3次没有收到心跳包，认为是通信出现问题，需要停止发送心跳，然后重新连接
            self:stopSendingPingPong()
            if self.allowReconnect then
                self.serverController:disconnectFromServer()
                self:connectToServer()
            end
        else
            self.serverController:sendPingPong()
            self.sendedPingPong = self.sendedPingPong + 1
        end
    end, self.pingPongInterval, false)
end

function NetworkConnector:stopSendingPingPong()
    if self.pingPongEntry then
        local scheduler = cc.Director:getInstance():getScheduler()
        scheduler:unscheduleScriptEntry(self.pingPongEntry)
        self.pingPongEntry = nil
    end
end

function NetworkConnector:login(zone, uid, params)
    self.serverController:login(zone, uid, luaTableToDict(params))
end

function NetworkConnector:logout()
    self.serverController:logout()
end

function NetworkConnector:isConnected()
    return self.serverController:isConnected()
end

function NetworkConnector:setEventCallback(callback)
    self.callback = callback
end

function NetworkConnector:setRawDataEventCallback(callback)
    self.rawDataCallback = callback
end

function NetworkConnector:setAllowReconnect(allow)
    self.allowReconnect = allow
end

function NetworkConnector:onCallback(eventType, params)
    if self.callback then
        self.callback(eventType, params)
    end
end

function NetworkConnector:connectToServer()
    self.serverController:connectToServer(self.ip, self.port)
end

function NetworkConnector:sendCmd(cmd, params, callback)
    if not self.canSendMsg then
        return false
    end
    local dict = nil
    if params then
        dict = luaTableToDict(params)
    else
        dict = CCDictionary:create()
    end
    self:sendCmdWithDict(cmd, dict, callback)
    return true
end

function NetworkConnector:sendCmdWithDict(cmd, dict, callback)
    if not self.msgCallback[cmd] then
        self.msgCallback[cmd] = {}
    end
    if callback then
        table.insert(self.msgCallback[cmd], callback)
    else
        table.insert(self.msgCallback[cmd], function() end)
    end

    self.serverController:sendCmd(cmd, dict)
end

function NetworkConnector:innerDataCallback(_serverController, eventType, params)
    local data = nil
    local dictData = nil
    if params then
        data = dictToLuaTable(params)
        dictData = params:objectForKey("params")
    end
    if eventType == NetworkConnector.EventType.CONNECT_SUCCESS then
        self:onCallback(eventType, data)
        self:startSendingPingPong()
    elseif eventType == NetworkConnector.EventType.CONNECT_FAILED then
        self.canSendMsg = false
        self:onCallback(eventType, data)
        self.connectEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function()
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.connectEntry)
            self.connectEntry = nil
            self:connectToServer()
        end, self.reconnectDelay, false)
    elseif eventType == NetworkConnector.EventType.CONNECT_LOST then
        self.canSendMsg = false
        if not self.allowReconnect then return end
        self:onCallback(eventType, data)
        self.msgCallback = {}
        self:stopSendingPingPong()
        self.connectEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function()
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.connectEntry)
            self.connectEntry = nil
            self:connectToServer()
        end, self.reconnectDelay, false)
    elseif eventType == NetworkConnector.EventType.LOGIN then
        self.canSendMsg = not data.errorMessage
        self:onCallback(eventType, data)
    elseif eventType == NetworkConnector.EventType.LOGOUT then
        self:onCallback(eventType, data)
    elseif eventType == NetworkConnector.EventType.PUBLIC_MSG then
        self:onCallback(eventType, data)
    elseif eventType == NetworkConnector.EventType.EXTENSION_RESPONSE then
        -- 客户端与服务器的通信大多是客户端发请求，服务器响应，这种情况客户端会有对应消息的回调函数，但如果是服务器主动发送的数据，客户端就不会有对应的回调函数
        if self.msgCallback[data.cmd] then
            local callback = self.msgCallback[data.cmd][1]
            table.remove(self.msgCallback[data.cmd], 1)
            callback(data.cmd, data.params, dictData)
        end
    elseif eventType == NetworkConnector.EventType.PINGPONG then
        -- 收到心跳包，将发送和接收次数重置
        self.sendedPingPong = 0
        self.receivedPingPong = 0
    end

    if self.rawDataCallback then
        self.rawDataCallback(eventType, data, params)
    end
end

return NetworkConnector