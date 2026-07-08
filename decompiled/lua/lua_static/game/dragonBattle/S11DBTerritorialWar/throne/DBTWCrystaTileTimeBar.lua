--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          水晶矿 倒计时                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTWCrystaTileTimeBar = class("DBTWCrystaTileTimeBar", cc.Node)

 --[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTWCrystaTileTimeBar:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")

    -- 背景
    local bg = CCLoadSprite:call("createScale9Sprite", "buildingtitle_bg.png")
    bg:setContentSize(cc.size(300,80))
    self:addChild( bg )

    -- 标题文本
    local titleLabel = cc.Label:createWithSystemFont(getLang("52525316"), "Helvetica", 20, cc.size(0.0,0))
    titleLabel:setColor(cc.c3b(192, 127, 21))
    titleLabel:setPositionY(16)
    self:addChild( titleLabel )

    -- 时间文本
    self.timeLabel = cc.Label:createWithSystemFont("", "Helvetica", 28, cc.size(0.0,0))
    self.timeLabel:setColor(cc.c3b(255, 29, 29))
    self.timeLabel:setPositionY(-14)
    self:addChild( self.timeLabel )
end

 --[[********************************************************************************************
 * setInfo -- 设置点信息的index标记                                                               *
 *                                                                                             *
 *=============================================================================================]]
function DBTWCrystaTileTimeBar:setInfo(cityIndex)
    self.cityIndex = cityIndex
end

 --[[********************************************************************************************
 * refreshDetail -- 重置倒计时时间，网络接口回调                                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTWCrystaTileTimeBar:refreshDetail(ref)
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    if self ~= nil and tolua.isnull(self) == false then 
        local data = dictToLuaTable(ref)
        if ref == nil then
            return
        end
        
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
        end

        self.nextCarTime = tonumber(data.carriageStartTime)/1000 - getTimeStamp()
        if self.nextCarTime <= 0 then 
            self:setDes("")
        else
            self:setDes(CC_SECTOA(self.nextCarTime)) --52525316=下一批晶矿马车即将到来
            self.entry = scheduleLuaScriptFunc(self, self.updateTime)
        end
    end
end

 --[[********************************************************************************************
 * resetTime -- 重置倒计时时间                                                                    *
 *              通过 WorldDetailCommand 协议，请求点信息，读取马车时间                               *
 *                                                                                             *
 *=============================================================================================]]
function DBTWCrystaTileTimeBar:resetTime()
    local cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if cityInfo then 
        registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
        local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
        local cmd = WorldDetailCommand:create(self.cityIndex, cityInfo:getProperty("tileServerId"))
        cmd:send()
    end
end

 --[[********************************************************************************************
 * initTime -- 创建视图                                                                          *
 *                                                                                             *
 *=============================================================================================]]
function DBTWCrystaTileTimeBar:initTime(time)
    -- 刷新时间，根据时间设置文本内容
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end

    self.nextCarTime = time/1000 - getTimeStamp()
    if self.nextCarTime <= 0 then 
        self:setDes("")
    else
        self:setDes(CC_SECTOA(self.nextCarTime)) --52525316=下一批晶矿马车即将到来
        self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    end
end

 --[[********************************************************************************************
 * updateTime -- 更新时间倒计时                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function DBTWCrystaTileTimeBar:updateTime()
    if tolua.isnull(self) and self.entry ~= nil  then 
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
        return
    end
    if not self.nextCarTime then return end

    self.nextCarTime = self.nextCarTime - 1
    if self.nextCarTime > 0 then 
        self:setDes(CC_SECTOA(self.nextCarTime)) --52525316=下一批晶矿马车即将到来
    else
        self:setDes("")
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
        end
        -- self:resetTime()
    end
end

 --[[********************************************************************************************
 * setDes -- 设置时间文本框                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function DBTWCrystaTileTimeBar:setDes(str)
    self.timeLabel:setString(str)
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTWCrystaTileTimeBar:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

return DBTWCrystaTileTimeBar