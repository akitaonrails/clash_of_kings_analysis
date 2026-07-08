--pve 主ui
local PVETeamChooseTime = class("PVETeamChooseTime", function()
    return PopupBaseView:create()
end)

function PVETeamChooseTime:ctor(cityIndex, marchNeedTime)
    self.cityIndex = cityIndex
    self.marchNeedTime = marchNeedTime
end

function PVETeamChooseTime:create(cityIndex, marchNeedTime)
    local view = PVETeamChooseTime.new(cityIndex, marchNeedTime)
    Drequire("game.PVE2023.PVETeamChooseTime_ui"):create(view)
    if view:initNode() then
        return view
    end
end

function PVETeamChooseTime:initNode(cityIndex)
    registerTouchHandler(self)
    CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_face")
    self.timeBtn={self.ui.m_btnTime1, self.ui.m_btnTime2, self.ui.m_btnTime3, self.ui.m_btnTime4}
    self.timeChecked = {self.ui.m_chooseTime1, self.ui.m_chooseTime2, self.ui.m_chooseTime3, self.ui.m_chooseTime4}
    self.timeLeftLabel = {self.ui.m_lbLeftTime1, self.ui.m_lbLeftTime2, self.ui.m_lbLeftTime3, self.ui.m_lbLeftTime4}
    self.chooseTime = 0
    -- 在初始化时将绑定函数与相应的选择时间进行映射
    self.functionMap = {
        ["onChooseTime1"] = 1,
        ["onChooseTime2"] = 2,
        ["onChooseTime3"] = 3,
        ["onChooseTime4"] = 4,
    }

    -- 遍历函数映射表，为每个绑定函数设置相应的选择时间
    for functionName, chooseTime in pairs(self.functionMap) do
        self[functionName] = function()
            self:onChooseTime(chooseTime)
        end
    end

    --遍历self.timeLeftLabel, 根据config设置剩余时间
    self.ctrl =  require("game.PVE2023.PVEMapCtl").getInstance()
    local pveConfig =self.ctrl:getPVEConfig()
    local timeConfig = pveConfig:getSettingConfig("rally").k1
    self.leftTimeConfig = {}
    -- 使用 gsub 函数分割timeConfig
    timeConfig:gsub("[^;]+", function(value)
        table.insert(self.leftTimeConfig, value)
    end)
    --todo 临时标签
    for i = 1, 4 do
        self.timeLeftLabel[i]:setString(self.leftTimeConfig[i].."分钟")
        if self.chooseTime < 1 
        and self.leftTimeConfig[i]*60 > self.marchNeedTime/1000 then
            self.chooseTime = i
        end
    end
 
    self.ui.m_lbDes:setString(getLang("52630557",format_time(self.marchNeedTime/1000)))

    --todo 临时标签
   
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang("52630563"))

    self:updateTimeStatus()
    self.ui.m_lbTili:setString("x1")
    return true
end

function PVETeamChooseTime:onEnter()
    self:scheduleUpdate()
end

function PVETeamChooseTime:onExit()
    self:unscheduleUpdate()
end

function PVETeamChooseTime:unscheduleUpdate()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function PVETeamChooseTime:scheduleUpdate()
    local function updateFunc(dt)
        if tolua.isnull(self) == false then

        end
    end
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updateFunc, 1.0, false)
end

function PVETeamChooseTime:updateFunc()

end

function PVETeamChooseTime:updateTimeStatus()
  
    for i = 1, 4 do
        if i == self.chooseTime then
            self.timeBtn[i]:setHighlighted(true)
            self.timeChecked[i]:setVisible(true)
        else
            self.timeBtn[i]:setHighlighted(false)
            self.timeChecked[i]:setVisible(false)
        end
    end
    self.ui.m_btnConfirm:setEnabled(self.chooseTime > 0)
end

function PVETeamChooseTime:onChooseTime(chooseTime)
    if self.leftTimeConfig[chooseTime]*60 < self.marchNeedTime/1000 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630757"))
        return
    end
    self.chooseTime = chooseTime
    self:updateTimeStatus()
end

function PVETeamChooseTime:onTouchBegan(x, y)
    if not touchInside(self.ui.m_bg, x, y) then
        return true
    end

    return false
end

function PVETeamChooseTime:onTouchMoved(x, y)

end

function PVETeamChooseTime:onTouchEnded(x, y)
    if not touchInside(self.ui.m_bg, x, y) then
        self:call("closeSelf")
    end
end

function PVETeamChooseTime:onClickConfirm()
    self:call("closeSelf")
    local instance = PVEMapController:call("getInstance")
    instance:call("reqMyTeamCommand", self.cityIndex, self.chooseTime -1)
end

return PVETeamChooseTime
