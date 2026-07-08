local DragonSkillList_New = class("DragonSkillList_New", function()
        return cc.Layer:create()
    end
)
DragonSkillList_New.__index = DragonSkillList_New
local column = 4 -- cell列数
------------------------------------------ DragonSkillList_New Start --------------------------------------------

function DragonSkillList_New:create(viewSize)
	local view = DragonSkillList_New.new()
    Drequire("game.NewDragon.DragonSkillList_New_ui"):create(view, 0, viewSize)
	if view:initView() == false then
		return nil
	end
  	return view
end

function DragonSkillList_New:ctor()
    self.subType = EDragonSkillType.Battle
end

function DragonSkillList_New:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:onClickPage1()
    return true
end

function DragonSkillList_New:refreshView()
    local m_data = {}
    local obtain = {}

    local totalDragonSkill = DragonController:call("getDragonSkillTotalUuid")
    for i=1,#totalDragonSkill do
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", totalDragonSkill[i])
        if skillInfo ~= nil then
            local index = skillInfo:call("getIndex")
            if index ~= -1 then
                index = 0
            end
            local skillId = skillInfo:call("getItemId")
            local quality = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(skillId), "quality"))
            local subtype = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(skillId), "subtype"))
            obtain[skillId] = 1

            if subtype == self.subType then
                m_data[skillId] = {skillId = skillId, quality = quality, obtain = 1, level = skillInfo:call("getLevel"), index = index}
            end
        end
    end

    local skillTotalVec = CCCommonUtilsForLua:getGroupByKey("dragon_skill")
    if skillTotalVec ~= nil then
        for k,v in pairs(skillTotalVec) do
            local isOn = CCCommonUtilsForLua:call("isPropOnById", tostring(k))
            local isShowInList = CCCommonUtilsForLua:call("getPropById", tostring(k), "isShowInList")
            if isOn and obtain[k] == nil and isShowInList == "1" and atoi(v.subtype) == self.subType then
                local quality = tonumber(v.quality)
                m_data[k] = {skillId = k, quality = quality, obtain = 0, level = 1, index = -1}
            end
        end
    end

    --是否获得 闲置中>装备中 品质 等级
    function sort(a,b)
        if a.obtain == b.obtain then
            --之前的排序结果看不出，修改为解锁>品质>等级
            if a.quality ~= b.quality then
                return a.quality > b.quality
            else
                return a.level > b.level
            end
            -- if a.index == b.index then
            --     if a.quality == b.quality then
            --         return a.level > b.level
            --     else
            --         return a.quality > b.quality
            -- end
            -- else
            --     return a.index < b.index
            -- end
        else
            return a.obtain > b.obtain
        end
    end       
    self.uniq_skillData = {}
    for k,v in pairs(m_data) do
        self.uniq_skillData[#self.uniq_skillData+1] = v
    end
    table.sort(self.uniq_skillData, sort)
    self.m_totalData = {}

    local obtainArr = {}
    local unObtainArr = {}
    local obtainDirty = false
    local unObtainDirty = false
    
    for index = 1, #self.uniq_skillData, 1 do
        if self.uniq_skillData[index].obtain == 1 then  
            if not obtainDirty then
                obtainDirty = true
                self.uniq_skillData[index].showTitle = true
            end
            table.insert(obtainArr, self.uniq_skillData[index])
        else
            if not unObtainDirty then
                unObtainDirty = true
                self.uniq_skillData[index].showTitle = true
            end
            table.insert(unObtainArr, self.uniq_skillData[index])
        end

        if #obtainArr == column then
            table.insert(self.m_totalData, obtainArr)
            obtainArr = {}
        end

        if unObtainDirty and #obtainArr > 0 then
            table.insert(self.m_totalData, obtainArr)
            obtainArr = {}
        end

        if #unObtainArr == column then
            table.insert(self.m_totalData, unObtainArr)
            unObtainArr = {}
        end
    end

    if #unObtainArr > 0 then
        table.insert(self.m_totalData, unObtainArr)
    end
    
    self.ui:setTableViewDataSource("m_skillTbl",self.m_totalData)  
end

function DragonSkillList_New:onEnter()
    MyPrint("DragonSkillList_New:onEnter")
    registerScriptObserver(self, self.refreshView, "dragonSkill_refresh_view")
    self:refreshView()
end

function DragonSkillList_New:onExit()
    unregisterScriptObserver(self, "dragonSkill_refresh_view")
end

function DragonSkillList_New:onTouchBegan(x, y)
    self.onTouch = false
    if touchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    end
    return true
end

function DragonSkillList_New:onTouchMoved(x, y)
end

function DragonSkillList_New:onTouchEnded(x, y)
    if not touchInside(self.ui.m_touchLayer, x, y) and (not self.onTouch) then
        self:removeFromParent()
    end
end

function DragonSkillList_New:onClickPage1()
    self.ui.m_pageBtn1:setEnabled(false)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(true)

    self.subType = EDragonSkillType.Battle
    self:refreshView()
end

function DragonSkillList_New:onClickPage2()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(false)
    self.ui.m_pageBtn3:setEnabled(true)

    self.subType = EDragonSkillType.Develop
    self:refreshView()
end

function DragonSkillList_New:onClickPage3()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(false)

    self.subType = EDragonSkillType.Assist
    self:refreshView()
end

return DragonSkillList_New







