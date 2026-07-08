--@Description: 强化经验道具使用界面
--@Author: HanXiaoQiang
--@Date: 2019-06-21 15:54:38
--@LastEditTime: 2019-06-21 15:54:41
local Glory6StrengthenExpGoodsView = class("Glory6StrengthenExpGoodsView",PopupBaseView)
local Glory6Manager = require("game.Glory6.Glory6Manager")
local Glory6NewArmyCommand = Drequire("game.Glory6.Glory6NewArmyCommand")

function Glory6StrengthenExpGoodsView:create(armyId,origonSkillId)
    local view = Glory6StrengthenExpGoodsView.new()
    Drequire("game.Glory6.Glory6StrengthenExpGoodsView_ui"):create(view)
    if view:initView(armyId,origonSkillId) then
        return view
    end
end

function Glory6StrengthenExpGoodsView:initView(armyId,origonSkillId)
    if not armyId then
        return false
    end
    self.armyId = armyId
    self.origonSkillId = origonSkillId    
    self.nowSkillList = Glory6Manager.armyData[self.origonSkillId]    
    local itemArr = ToolController:call("getToolIdsByType", ToolItemType.Glory6Strengthen_tType)
    local itemIdTbl = arrayToLuaTable(itemArr)
    self.expTools = {}
    for k,v in pairs(itemIdTbl) do
        local tinfo = ToolController:call("getToolInfoByIdForLua", v)
        if tinfo then            
            table.insert(self.expTools, {origonSkillId=self.origonSkillId,tinfo=tinfo,parent=self})
        end
    end
    self.ui:setTableViewDataSource("m_listTableView",self.expTools)
    self:updateProgressInfo()
    return true
end

function Glory6StrengthenExpGoodsView:onEnter()
    self:setTitleName(getLang("5000030"))
    registerScriptObserver(self,self.refreshView,"msg.Glory6StrengthenExpGoodsView.refreshView")
end

function Glory6StrengthenExpGoodsView:onExit()
    unregisterScriptObserver(self,"msg.Glory6StrengthenExpGoodsView.refreshView")
    
    if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
        local view = Drequire("game.Glory6.Glory6StrengthenPopupView_v2025"):create(self.armyId,self.origonSkillId,false)
        PopupViewController:addPopupView(view)
    else 
        local view = Drequire("game.Glory6.Glory6StrengthenPopupView"):create(self.armyId,self.origonSkillId,false)
        PopupViewController:addPopupView(view)
    end 
   
end

function Glory6StrengthenExpGoodsView:updateProgressInfo()
    self.nowSkillList = Glory6Manager.armyData[self.origonSkillId]
    local nowLevel = self.nowSkillList.level
    local nextLevel = self.nowSkillList.nextLevel
    local nowSkillId = self.nowSkillList.nowSkillId
    local nowExp = self.nowSkillList.exp
    local expAdd = CCCommonUtilsForLua:getPropById(nowSkillId,"exp_add")
    self.ui.txt_level:setString("Lv."..nowLevel)
    local skillName = CCCommonUtilsForLua:call("getPropById",tostring(nowSkillId),"name")
    self.ui.txt_skillName:setString(getLang(skillName))

    if Glory6Manager.getStrenType(nowSkillId) == StrenType.TopMax then
        --最大等级显示  max
        self.ui.txt_skillExpProgress:setString("max")
        self.lock = true
    else
        local m_AllExp = tonumber(CCCommonUtilsForLua:call("getPropById",tostring(nowSkillId),"exp"))--升级经验要求
        if m_AllExp ~= 0 and nowExp then
            local nowScaleX = nowExp / m_AllExp     
            self.ui.txt_skillExpProgress:setString(nowExp.."/"..m_AllExp)
            self.ui.m_progressSpr:setScaleX(math.min(nowScaleX,1))
        end
    end
end

function Glory6StrengthenExpGoodsView:refreshView(dict)
    local tbl = dictToLuaTable(dict)
    local skillTbl = {
        armyId = tbl.armyId,
        exp = tbl.exp,
        level = tbl.level,
        skillId = tbl.skillId,
        uid = tbl.uid,
        uuid = tbl.uuid,
    }
    Glory6Manager.RefreshArmyData(skillTbl ,nil)
    local itemArr = ToolController:call("getToolIdsByType", ToolItemType.Glory6Strengthen_tType)
    local itemIdTbl = arrayToLuaTable(itemArr)
    self.expTools = {}
    for k,v in pairs(itemIdTbl) do
        local tinfo = ToolController:call("getToolInfoByIdForLua", v)
        if tinfo then
            table.insert(self.expTools, {origonSkillId=self.origonSkillId,tinfo=tinfo,parent=self})
        end
    end
    local offset = self.ui.m_listTableView:getContentOffset()
    self.ui.m_listTableView:reloadData()
    self.ui.m_listTableView:setContentOffset(offset)
    self:updateProgressInfo()
end

function Glory6StrengthenExpGoodsView:reqStrengthByExp(itemUuid)
    if self.lock then 
        LuaController:flyHint("", "", getLang("5000093"))
    else
        -- dump(self.nowSkillList.uuid,"hxq uuid is ")
        Glory6NewArmyCommand:reqStrengthenByTool(tostring(self.nowSkillList.uuid),itemUuid)
    end
end

return Glory6StrengthenExpGoodsView