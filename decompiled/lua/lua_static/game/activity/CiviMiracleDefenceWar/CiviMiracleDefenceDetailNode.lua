--@Description: 活动详情子界面
--@Author: HanXiaoQiang
--@Date: 2019-12-17 17:41:09
--@LastEditTime: 2019-12-17 17:42:01
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceDetailNode = class("CiviMiracleDefenceDetailNode",cc.Node)
local SEC_OF_MIN  = 60
local SEC_OF_HOUR = 3600
local SEC_OF_DAY = 86400
local num_png_map = {
    ["0"] = CCLoadSprite:call("getSF", "mul_gi_000.png"),
    ["1"] = CCLoadSprite:call("getSF", "mul_gi_001.png"),
    ["2"] = CCLoadSprite:call("getSF", "mul_gi_002.png"),
    ["3"] = CCLoadSprite:call("getSF", "mul_gi_003.png"),
    ["4"] = CCLoadSprite:call("getSF", "mul_gi_004.png"),
    ["5"] = CCLoadSprite:call("getSF", "mul_gi_005.png"),
    ["6"] = CCLoadSprite:call("getSF", "mul_gi_006.png"),
    ["7"] = CCLoadSprite:call("getSF", "mul_gi_007.png"),
    ["8"] = CCLoadSprite:call("getSF", "mul_gi_008.png"),
    ["9"] = CCLoadSprite:call("getSF", "mul_gi_009.png"),
}

function CiviMiracleDefenceDetailNode:create(viewSize)
    local node = CiviMiracleDefenceDetailNode.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceDetailNode_ui"):create(node,0,viewSize)
    if node:initNode() then
        return node
    end
end

function CiviMiracleDefenceDetailNode:initNode()
    self.ctl =  DataController.CiviMiracleDefenceController
    self.lessTime = 0 --倒计时时间段
    self.updateTimeCache = {}
    self.ui.m_titleLabel:setString(getLang("10300001"))
    CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracle_face")
    CCLoadSprite:call("loadDynamicResourceByName", CiviMiracleConstData.dynamicRes)
    return true
end

function CiviMiracleDefenceDetailNode:onEnter()
    self:refresh()
    local function callback() self:refresh() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, CiviMiracleConstData.refreshDetailNode)
end

function CiviMiracleDefenceDetailNode:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    CCSafeNotificationCenter:unregisterScriptObserver(self, CiviMiracleConstData.refreshDetailNode)
end

--@description: 阶段切换刷新
--@param : nil
--@return: nil
function CiviMiracleDefenceDetailNode:refresh()
    local now = getTimeStamp()
    local endTime = self.ctl:getEndTime()
    if now < endTime then
        self.lessTime = endTime - now
        self:registerUpdate()
    end
    --[[ 
        10300007=活动开启倒计时
        10300008=活动结束倒计时
        10300004=开始迎战
        10300009=活动结算中
     ]]
    switch = {
        [CiviMiracleConstData.StageType.Prepare] = function ( ... )
            self.ui.m_tipsLabel:setString(getLang("10300007"))
        end,
        [CiviMiracleConstData.StageType.Sign] = function ( ... )
            self.ui.m_tipsLabel:setString(getLang("10300008"))        
        end,
        [CiviMiracleConstData.StageType.Defence] = function ( ... )
            self.ui.m_tipsLabel:setString(getLang("10300004"))            
        end,
        [CiviMiracleConstData.StageType.Result] = function ( ... )
            self.ui.m_tipsLabel:setString(getLang("10300009"))                       
        end,
    }
    -- dump(self.ctl:getStage(),"hxq self.ctl:getStage() is ")
    if switch[self.ctl:getStage()] then
        switch[self.ctl:getStage()]() 
    end
    local CiviMiracleManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
    local spriteName = CiviMiracleManager.getMiracleBuildPictureByState()    
    if CCLoadSprite:call("getSF", spriteName) then
        self.ui.m_miracleBuildSpr:setSpriteFrame(CCLoadSprite:call("getSF", spriteName))                         
    end
end


--@description: 注册定时器
--@param : nil
--@return: nil
function CiviMiracleDefenceDetailNode:registerUpdate( ... )
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end      
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))        
    self:updateTime(0)
end

--@description: 更新函数
--@param : time
--@return: nil
function CiviMiracleDefenceDetailNode:updateTime(dt)
    if self.lessTime >= 0 then
        self.lessTime = self.lessTime - dt
        -- self.ui.m_timeLabel:setString(self:format_time(self.lessTime))
        local str = self:format_time(self.lessTime)    
        for i=1, 7 do             
            local char = tostring(string.charAt( str,i ))            
            if nil == self.updateTimeCache[i] or self.updateTimeCache[i] ~= char then
                self.updateTimeCache[i] = char
                if num_png_map[char] then
                    self.ui["m_num"..i]:setSpriteFrame(num_png_map[char])
                end
            end
        end
    else
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
        self.ctl:sendReqServerCmd(CiviMiracleConstData.MESSAGE_TYPE[1])
    end
end

function CiviMiracleDefenceDetailNode:format_time(t)
    local day = math.floor( t / SEC_OF_DAY )
    local hour = math.floor((t % SEC_OF_DAY) / SEC_OF_HOUR )
    local min  = math.floor ((t % SEC_OF_DAY % SEC_OF_HOUR) / SEC_OF_MIN)
    local sec  = t - day * SEC_OF_DAY - hour * SEC_OF_HOUR - min * SEC_OF_MIN
    return string.format("%01d%02d%02d%02d",day, hour, min, sec)
end

return CiviMiracleDefenceDetailNode