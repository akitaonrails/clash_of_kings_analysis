local CivilizationPrestigeBuffView = class("CivilizationPrestigeBuffView", function() return PopupBaseView:call("create") end)
CivilizationPrestigeBuffView.__index = CivilizationPrestigeBuffView

local cellHeight = 40
function CivilizationPrestigeBuffView:create(curType, curPrestige)
    local ret = CivilizationPrestigeBuffView.new()
    Drequire("game.civilization.prestige.CivilizationPrestigeBuffView_ui"):create(ret, 1)
    if ret:initView(curType, curPrestige) == false then
        return nil
    end
    return ret
end

function CivilizationPrestigeBuffView:initView(curType, curPrestige)
    -- CCLoadSprite:call("doResourceByCommonIndex",520, true);
    self.ui.m_titleLabel:setString(getLang("190366"))
    self.ui.m_lvLabel:setString(getLang("190364"))
    self.ui.m_buffLabel:setString(getLang("190406"))

    self:registerTouchFuncs()

    local featureData = CivilizationController:getCivilizationFeatureData()
    if not featureData[curType] then
        return false
    end

    local reputationData = CivilizationController:getReputationGroup()
    local info = {}
    local curLevel = CivilizationController:getReputaTionLevelByPoint(curPrestige)
    for _, feature in pairs(featureData[curType]) do
        info[#info+1] = {feature = feature, reputationData = reputationData, curLevel = curLevel, reputation_level = feature[1].reputation_level}
    end
    table.sort(info, function(a, b) 
            return a.feature[1].reputation_level < b.feature[1].reputation_level            
        end)

    self.m_info = info
    for _, data in pairs(info) do
        if #data.feature > 1 then
            table.sort(data.feature, function(a, b) 
                    return tonumber(a.id) < tonumber(b.id)
                end)
        end
    end
    self.ui:setTableViewDataSource("m_listTableView", info)
    local curLevel = CivilizationController:getCurCivilizationPrestigeLevel()
    local index = 0
    local offset = 0
    local curCellHeight =0
    for i, data in ipairs(info) do
        if curLevel > data.reputation_level then
            index = i
            offset = offset + #data.feature * cellHeight
        else
            curCellHeight = #data.feature * cellHeight
            break
        end
    end
    local srcPos = self.ui.m_listTableView:getContentOffset()
    -- local cellHeight = 240
    local viewSize = self.ui.m_listNode:getContentSize()
    local offsetY = srcPos.y + offset - (viewSize.height - curCellHeight)/2
    self.ui.m_listTableView:setContentOffset(cc.p(srcPos.x, offsetY))
    checkTableViewOffsetRange(self.ui.m_listTableView)

    return true;
end

function CivilizationPrestigeBuffView:onEnter()
    -- registerScriptObserver(self, self.getDataBack, "Civilization_Info_Refresh")
end

function CivilizationPrestigeBuffView:onExit()
    -- unregisterScriptObserver(self, "Civilization_Info_Refresh")
end

function CivilizationPrestigeBuffView:onCloseButtonClick()
    dump("onCloseButtonClick ")
    self:closeSelf()
end

function CivilizationPrestigeBuffView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode , x , y) then
        self.touchType = 1
        return true
    end
end
function CivilizationPrestigeBuffView:onTouchMoved(x, y)
    
end
function CivilizationPrestigeBuffView:onTouchEnded(x, y)
    if self.touchType == 1 and not touchInside(self.ui.m_touchNode , x , y) then
        self:closeSelf()
    end
end

function CivilizationPrestigeBuffView:cellSizeForTable(tab, idx)
    local feature = self.m_info[idx+1].feature
    -- dump("nums is: "..tostring(nums))
    return 550, cellHeight * #feature
end










return CivilizationPrestigeBuffView