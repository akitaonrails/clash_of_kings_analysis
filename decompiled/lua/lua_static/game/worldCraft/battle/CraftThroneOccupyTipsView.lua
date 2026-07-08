-- 占领大天使神殿提示

local CraftThroneOccupyTipsView = class("CraftThroneOccupyTipsView", cc.Node)

function CraftThroneOccupyTipsView.create(nodeSize, contentSize)
    return CraftThroneOccupyTipsView.new(nodeSize, contentSize)
end

function CraftThroneOccupyTipsView:ctor(nodeSize, contentSize)
    Drequire("game.worldCraft.battle.CraftThroneOccupyTipsView_ui"):create(self, 0)
    self:initNode(nodeSize, contentSize)
end

function CraftThroneOccupyTipsView:initNode(nodeSize, contentSize)  --view初始化函数
    self:setPosition(contentSize.width / 2, contentSize.height - 180)
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    if atoi(self.ctrl.occupyData.wcbo) > 0 then
        self:setViewData(self.ctrl.occupyData)
    end
end

function CraftThroneOccupyTipsView:updateTime(t)
    if self.occupyTime and self.startTime and atoi(self.wcbo) > 0 then
        local now = WorldController:call("getInstance"):call("getTime")
        local leftTime = now - self.startTime + self.occupyTime
        if leftTime > 0 then
            if self.wcbo == self.ctrl.camp then
                self.ui.m_lblTips:setString(getLang("690092", CC_SECTOA(leftTime/1000)))
            else
                self.ui.m_lblTips:setString(getLang("690093", CC_SECTOA(leftTime/1000)))
            end
        end
    else
        self:setVisible(false)
    end
end

function CraftThroneOccupyTipsView:closeThroneOccupy()
    self:setVisible(false)
end

function CraftThroneOccupyTipsView:showThroneOccupy(dict)
    local tbl = dictToLuaTable(dict)
    self:setViewData(tbl)
end

function CraftThroneOccupyTipsView:setViewData(tbl)
    self.wcbo = atoi(tbl.wcbo)
    self.ui.m_bg1:setVisible(self.wcbo == 2)
    self.ui.m_bg2:setVisible(self.wcbo == 1)
    if self.wcbo == 1 then -- 红色
        self.occupyTime = tonumber(tbl.wcbtt1) or 0
    else
        self.occupyTime = tonumber(tbl.wcbtt2) or 0
    end
    self.startTime = tonumber(tbl.wcbst) or 0
    self:setVisible(true)
end

function CraftThroneOccupyTipsView:onEnter()
    registerScriptObserver(self, self.closeThroneOccupy, "msg.craft.closeThroneOccupy")
    registerScriptObserver(self, self.showThroneOccupy, "msg.craft.throneOccupy")
	self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 0.5, false)
end

function CraftThroneOccupyTipsView:onExit()
    unregisterScriptObserver(self, "msg.craft.closeThroneOccupy")
    unregisterScriptObserver(self, "msg.craft.throneOccupy")
	if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
end

function CraftThroneOccupyTipsView:onSceneChanged(sceneId)
    if sceneId == SCENE_ID_WORLD then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

return CraftThroneOccupyTipsView