
local Glory6Manager = require("game.Glory6.Glory6Manager")

Glory6SkillTransferSelectView = class("Glory6SkillTransferSelectView",
    function ()
        return PopupBaseView:create()
    end
    )
Glory6SkillTransferSelectView.__index = Glory6SkillTransferSelectView

function Glory6SkillTransferSelectView:create(skillId, m_armyId)
     local view = Glory6SkillTransferSelectView.new()
     Drequire("game.Glory6.Glory6SkillTransferSelectView_ui"):create(view)
     if view:initView(skillId, m_armyId) then
        return view
     end
end

function Glory6SkillTransferSelectView:initView(skillId, m_armyId)
    local function touchHandle( eventType, x, y )
        print("DragonTowerRewardsCell touchHandle", eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(false)
    self.ui.m_nameLabel:setString(getLang("101725"))
    self.skillId = skillId
    self.m_armyId = m_armyId
    self.skillData = {}
    for k, v in pairs(Glory6Manager.armyData or {}) do
        --处理，除去自身技能数据
        local limitLv = Glory6Manager.transferLimitLv
        if k ~= self.skillId and v.level>=limitLv then
            v.transferSkillId = self.skillId
            v.target_armyId = self.m_armyId
            self.skillData[#self.skillData+1] = v
        end
    end

    function sortByArmyId(a, b)
        if a.armyId and b.armyId then
            return tonumber(a.armyId) < tonumber(b.armyId)
        end
    end
    table.sort( self.skillData, sortByArmyId )
    if #self.skillData == 0 then
        self.ui.m_LabelTip:setString(getLang("101742"))
        self.ui.m_infoList:setVisible(false)
    else
        self.ui.m_LabelTip:setVisible(false)
        self.ui:setTableViewDataSource("m_tableView", self.skillData)
        self.ui.m_tableView:reloadData()
        -- dump(self.skillData,"hxq self.skillData is")
    end

    return true
end

function Glory6SkillTransferSelectView:refreshData()

end

function Glory6SkillTransferSelectView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touch = true
    else
        self.touch = false
    end
    return true
end

function Glory6SkillTransferSelectView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchLayer, x, y) and not self.touch then
        self:onClickClose()
    end
end

function Glory6SkillTransferSelectView:onEnter()
    local function onRefresh( ref )
        local params = tolua.cast(ref, "CCDictionary")
        local tbl = dictToLuaTable(params)
        -- dump(tbl,"hxq Glory6StrengthenPopupView ( tbl ) ")
        
        local sourceArmySkill = tbl.sourceArmySkill
        local targetArmySkill = tbl.targetArmySkill
        -- Glory6Manager.RefreshArmyData( tbl ,tbl.count)
        -- self:refreshData()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "Glory6_transferSkill_make")

    local close = function ()
        self:onClickClose()
    end
    local handler2 = t:registerHandler(close)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "Glory6_transferSkill_sure")
end

function Glory6SkillTransferSelectView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_transferSkill_make")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_transferSkill_sure")
end


function Glory6SkillTransferSelectView:onClickClose()
    tolua.cast(self, "PopupBaseView")
    self:call("closeSelf")
end

return Glory6SkillTransferSelectView