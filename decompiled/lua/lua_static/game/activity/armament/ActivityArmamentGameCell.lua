---
--- Created by pengzhou.
--- DateTime: 2018/4/18 下午4:20
---

local ActivityArmamentGameCell = class("ActivityArmamentGameCell", function()
    return cc.Layer:create()
end)

function ActivityArmamentGameCell:create(data)
    local ret = ActivityArmamentGameCell.new()
    Drequire("game.activity.armament.ActivityArmamentGameCell_ui"):create(ret,0)

    ret:setData(data)
    return ret
end

function ActivityArmamentGameCell:setData(data)

    self.m_data = data
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    --dump(data,"setData")

    self.ui.m_numLabel:setVisible(false)
    self.ui.m_numSprite1:setVisible(false)

    if data.index == "1" or data.index == "3" then
        local icon = nil
        if data.target == "1" then
            icon = "Alliance_Ranking2.png"
        elseif data.target == "2" then
            icon = "Alliance_Ranking3.png"
        elseif data.target == "3" then
            icon = "Alliance_Ranking4.png"
        end

        if icon then
            local frame = CCLoadSprite:call("getSF", icon)
            self.ui.m_numSprite1:setSpriteFrame(frame)
            self.ui.m_numSprite1:setVisible(true)
        else
            self.ui.m_numLabel:setString(data.target)
            self.ui.m_numLabel:setVisible(true)
        end

    else
        self.ui.m_numLabel:setString(CC_CMDITOA(tonumber(data.target)))
        self.ui.m_numLabel:setVisible(true)
    end


    local rwd = GlobalData:call("getCachedRewardData", data.reward)
    self.rwdData = arrayToLuaTable(rwd)
    if #self.rwdData > 0 then
        self:initRewardList()
    end


end

function ActivityArmamentGameCell:initRewardList()

    self.ui.m_iconListNode:removeAllChildren()

    for i, v in ipairs(self.rwdData) do
        local icon = Drequire("game.activity.armament.ActivityArmamentGameIcon"):create(v)
        self.ui.m_iconListNode:addChild(icon)
        icon:setPositionX((i-1) * icon:getContentSize().width)

        if i >= 5 then
            break
        end
    end
end

function ActivityArmamentGameCell:refreshRewardList(ref)
    if not ref then
        return
    end
    local rwdId = ref:getCString()
    if rwdId == "" then
        return
    end

    if rwdId ~= self.m_data.reward then return end

    local rwd = GlobalData:call("getCachedRewardData", self.m_data.reward)
    self.rwdData = arrayToLuaTable(rwd)
    if #self.rwdData > 0 then
        self:initRewardList()
    end

end

function ActivityArmamentGameCell:onEnter()
    registerScriptObserver(self, self.refreshRewardList, MSG_GET_REWARD_DETAIL_BACK)
end

function ActivityArmamentGameCell:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function ActivityArmamentGameCell:isTouched(x,y)
    local childTable = self.ui.m_iconListNode:getChildren()

    for i, v in ipairs(childTable) do
        if isTouchInside(v ,x,y) then
            return self.rwdData[i].value.id
        end
    end
    return nil
end

return ActivityArmamentGameCell