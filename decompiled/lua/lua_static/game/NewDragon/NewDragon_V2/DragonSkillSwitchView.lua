local DragonSkillSwitchView = class("DragonSkillSwitchView", PopupBaseView)

--切页数量
local const_page_max = 5

--有效码
local DragonModelCode = 
{
    Success = 1, --可切换
    Occupied = 2, --被占用
    Expired = 3, --龙技能不存在
}

function DragonSkillSwitchView:ctor(dragonUuid)
    Drequire("game.NewDragon.NewDragon_V2.DragonSkillSwitchView_ui"):create(self, 1)

    self.dragonUuid = dragonUuid
    self.dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
    self.dragonId = self.dragonInfo:call("getBaseId")
    self.page = 1

    self:initView()
end

function DragonSkillSwitchView:initView()
    require("game.NewDragon.NewDragon_V2.SkillSwitchManager"):reqSwitchData(self.dragonUuid)

    local dragonName = CCCommonUtilsForLua:call("getNameById", self.dragonId)
    self.ui.m_titleTxt:setString(dragonName)
    self.ui.m_skillTable._saveOriginOffset = true
end

function DragonSkillSwitchView:refreshView(param)
    self.modelData = dictToLuaTable(param)
    self.skillData = {}
    self.unlockData = {}

    self.mult = atoi(self.modelData.mult)
    for _, model in ipairs(self.modelData.modelArr) do
        local nIdx = string.join("", "m_name", model.page)
        local lIdx = string.join("", "m_lockNode", model.page)
        local uIdx = string.join("", "m_unlockNode", model.page)

        if model.name and model.name ~= "" then
            self.ui[nIdx]:setString(model.name)
        else
            self.ui[nIdx]:setString(getLang("52034830", model.page))
        end

        local actived = (model.actived == "1")
        if actived then
            self.skillData[model.page] = model.skillArr
            self.ui[lIdx]:setVisible(false)
            self.ui[uIdx]:setVisible(true)
        else
            self.ui[lIdx]:setVisible(true)
            self.ui[uIdx]:setVisible(false)
            
            local gIdx = string.join("", "m_lockGold", model.page)
            local fix = CCCommonUtilsForLua:call("getEffectValueByNum", 6252)
            if  fix > 0 then
                local baseValue = model.activeCost
                local checkValue = math.max(0, baseValue * (1 - fix/100))
                local cost = math.floor(checkValue)
                model.activeCost = cost
            end
            self.ui[gIdx]:setString(CC_CMDITOA(model.activeCost))
        end

        self.unlockData[model.page] = 
        {
            ["active"] = actived,
            ["cost"] = atoi(model.activeCost)
        }
    end

    self:onClickPage1()
end

function DragonSkillSwitchView:refreshName(param)
    if param then
        local data = dictToLuaTable(param)

        if data.name and data.infoDic.page then
            local nIdx = string.join("", "m_name", data.infoDic.page)
            self.ui[nIdx]:setString(data.name)
        end
    end
end

function DragonSkillSwitchView:refreshPage(param)
    if param then
        local model = dictToLuaTable(param)
        -- dump(model, "refreshPage")
        if model.page then
            local nIdx = string.join("", "m_name", model.page)
            local lIdx = string.join("", "m_lockNode", model.page)
            local uIdx = string.join("", "m_unlockNode", model.page)

            self.skillData[model.page] = model.skillArr
            self.ui[lIdx]:setVisible(false)
            self.ui[uIdx]:setVisible(true)
            self.ui[nIdx]:setString(getLang("52034830", model.page))

            self.unlockData[model.page].active = true

            -- local fName = string.join("", "onClickPage", model.page)
            -- self[fName](self, atoi(model.page))

            self:changePage(model.page)
        end
    end
end

function DragonSkillSwitchView:refreshSkill(param)
    if param then
        local data = dictToLuaTable(param)
        -- dump(data, "refreshSkill")
        if data.infoDic and data.infoDic.page then
            local skillArr = self.skillData[tostring(data.infoDic.page)]
            for i, skill in ipairs(skillArr) do
                if i == atoi(data.index) + 1 then
                    skill.uuid = data.uuid
                    skill.skillId = data.skillId
                    skill.level = data.level
                    skill.strengthenLevel = data.strengthenLevel
                    break
                end
            end
        end
    end
end

function DragonSkillSwitchView:refreshTab()
    -- local fName = string.join("", "onClickPage", tostring(self.page))
    -- self[fName](self, atoi(self.page))

    self:changePage(self.page)
end

function DragonSkillSwitchView:reqReplace(param)
    if param then
        local data = dictToLuaTable(param)
        local replaceUuid = data.replaceUuid
        local dragonUuid = data.dragonUuid
        local uuid = data.uuid
        -- dump(data, "reqReplace")
        require("game.NewDragon.NewDragon_V2.SkillSwitchManager"):replace(dragonUuid, self.page, replaceUuid, uuid)
    end
end

function DragonSkillSwitchView:onEnter()
    registerScriptObserver(self, self.refreshView, "msg.skillSwitch.data")
    registerScriptObserver(self, self.refreshName, "msg.skillSwitch.name")
    registerScriptObserver(self, self.refreshPage, "msg.skillSwitch.unlockPage")
    registerScriptObserver(self, self.refreshSkill, "msg.skillSwitch.skill")
    registerScriptObserver(self, self.reqReplace, "msg.skillSwitch.replace")
    registerScriptObserver(self, self.refreshTab, "dragonSkill_refresh_view")
end

function DragonSkillSwitchView:onExit()
    unregisterScriptObserver(self, "msg.skillSwitch.data")
    unregisterScriptObserver(self, "msg.skillSwitch.name")
    unregisterScriptObserver(self, "msg.skillSwitch.unlockPage")
    unregisterScriptObserver(self, "msg.skillSwitch.skill")
    unregisterScriptObserver(self, "msg.skillSwitch.replace")
    unregisterScriptObserver(self, "dragonSkill_refresh_view")
end

function DragonSkillSwitchView:changePage(page)
    if self.unlockData[tostring(page)] and not self.unlockData[tostring(page)].active then
        local cost = self.unlockData[tostring(page)].cost
        self:unlockPage(page, atoi(cost))
        return
    end

    local skillTable = self.skillData[tostring(page)]
    self.skillTypeTbl = { }--技能类型对应列表

    self:changeBtnState(page)
    self.page = atoi(page)

    local data = {}
    for i = 1, #skillTable do
    	local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skillTable[i].uuid)
    	if skillInfo then
			local index = skillInfo:call("getIndex")
			local skillItemId = skillInfo:call("getItemId")
			local skill_type = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillItemId, "skill_type")
			--1:初始技能(不设限制) >1:其他技能
			if skill_type ~= "" and skill_type ~= "1" then
				self.skillTypeTbl[skill_type] = 1
			end
    		local unlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.dragonUuid, atoi(skillTable[i].index))
    		table.insert(data, {
                uuid = skillTable[i].uuid, 
                dragonUuid = self.dragonUuid,  
                skillArr = skillTable,
                index = atoi(skillTable[i].index),
                order = unlockLevel,
                rootView = self,
                fromModel = true,
            })
        else
            local skillItemId = skillTable[i].skillId
            local skill_type = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillItemId, "skill_type")
			--1:初始技能(不设限制) >1:其他技能
			if skill_type ~= "" and skill_type ~= "1" then
				self.skillTypeTbl[skill_type] = 1
            end

            local unlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.dragonUuid, index)
            table.insert(data, {
                uuid = skillTable[i].uuid, 
                dragonUuid = self.dragonUuid, 
                modelData = {
                    fake = true, --模板里面的技能已阵亡
                    skillId = skillItemId,
                    level = atoi(skillTable[i].level),
                    strengthenLevel = atoi(skillTable[i].strengthenLevel),
                },
                skillArr = skillTable,
                index = atoi(skillTable[i].index),
                order = unlockLevel,
                rootView = self, 
                fromModel = true,
            })
        end
    end

    local function sort(a, b) return a.order < b.order end
    table.sort(data, sort)

    self.ui:setTableViewDataSource("m_skillTable", data)
end

function DragonSkillSwitchView:changeBtnState(page)
    for index = 1, const_page_max do 
        local pIdx = string.join("", "m_pageBtn", tostring(index))
        if index == atoi(page) then
            self.ui[pIdx]:setEnabled(false)
        else
            self.ui[pIdx]:setEnabled(true)
        end
    end

    self.ui.m_activeBtn:setEnabled(true)
end

function DragonSkillSwitchView:changePageAndResetOffset(page)
    self.ui.m_skillTable._saveOriginOffset = false
    self:changePage(page)
    self.ui.m_skillTable._saveOriginOffset = true
end

function DragonSkillSwitchView:onClickPage1()
    self:changePageAndResetOffset(1)
end

function DragonSkillSwitchView:onClickPage2()
    self:changePageAndResetOffset(2)
end

function DragonSkillSwitchView:onClickPage3()
    self:changePageAndResetOffset(3)
end

function DragonSkillSwitchView:onClickPage4()
    self:changePageAndResetOffset(4)
end

function DragonSkillSwitchView:onClickPage5()
    self:changePageAndResetOffset(5)
end

function DragonSkillSwitchView:changeName(page)
    local view = Drequire("game.NewDragon.NewDragon_V2.DragonSkillChangeName").new(page, self.dragonUuid)
    PopupViewController:addPopupView(view)
end

function DragonSkillSwitchView:onClickName1()
    self:changeName(1)
end

function DragonSkillSwitchView:onClickName2()
    self:changeName(2)
end

function DragonSkillSwitchView:onClickName3()
    self:changeName(3)
end

function DragonSkillSwitchView:onClickName4()
    self:changeName(4)
end

function DragonSkillSwitchView:onClickName5()
    self:changeName(5)
end

function DragonSkillSwitchView:onClickSkillList()
    local title = self.ui.m_titleTxt:getString()
    local view = Drequire("game.NewDragon.NewDragon_V2.DragonSkillSwitchListView").new(title)
    PopupViewController:addPopupInView(view)
end

function DragonSkillSwitchView:unlockPage(page, gold)
    if self.unlockData[tostring(page - 1)].active == false then
        LuaController:flyHint("", "", getLang("52034858"))
        return
    end

    local function callback() 
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        if gold > playerInfo:getProperty("gold") then
            YesNoDialog:call("gotoPayTips")
            return
        end
        require("game.NewDragon.NewDragon_V2.SkillSwitchManager"):unlock(self.dragonUuid, page)
    end
    local func = cc.CallFunc:create(callback)
    YesNoDialog:call("showButtonAndGold", getLang("52034829", ""), func, getLang("146314"), gold)
end

function DragonSkillSwitchView:getValidCode()
    local skillArr = self.skillData[tostring(self.page)]
    if not skillArr then return DragonModelCode.Expired end

    for _, skill in ipairs(skillArr) do
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skill.uuid)
        if skillInfo then
            local ownerId = skillInfo:call("getOwnerId")
            if ownerId ~= "" and ownerId ~= self.dragonId then
                return DragonModelCode.Occupied, skill.skillId
            end
        else
            return DragonModelCode.Expired
        end
    end

    return DragonModelCode.Success
end

function DragonSkillSwitchView:getSwitchCost()
    local dragon = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
    local skill = dragon:call("getSkill")
    local skillArr = string.split(skill, "|")

    local skillSet = {}
    for _, uuid in ipairs(skillArr) do
        skillSet[uuid] = true
    end

    local costSum = 0
    local modelArr = self.skillData[tostring(self.page)]
    local same = true

    for _, skill in ipairs(modelArr) do
        if not skillSet[skill.uuid] then
            local cost = CCCommonUtilsForLua:call("getPropById", skill.skillId, "learn_gold")
            costSum = costSum + atoi(cost)
            same = false
        end
    end

    return math.ceil(costSum * self.mult), same
end

function DragonSkillSwitchView:onClickActive()
    local validCode, skillId = self:getValidCode()
    -- Dprint("validCode", validCode)
    if validCode == DragonModelCode.Occupied then
        local skillName = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "name")
        LuaController:flyHint("", "", getLang("52034824", getLang(skillName)))
        return 

    elseif validCode == DragonModelCode.Expired then
        LuaController:flyHint("", "", getLang("52034825"))
        return
    end
    
    local gold, same = self:getSwitchCost()
    if gold == 0 and same then
        LuaController:flyHint("", "", getLang("52034836"))
        return
    end

    local function callback() 
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        if gold > playerInfo:getProperty("gold") then
            YesNoDialog:call("gotoPayTips")
            return
        end
        require("game.NewDragon.NewDragon_V2.SkillSwitchManager"):active(self.dragonUuid, self.page)
    end
    local func = cc.CallFunc:create(callback)
    YesNoDialog:call("showButtonAndGold", getLang("52034828", ""), func, getLang("146314"), gold)
end

function DragonSkillSwitchView:onClickDetail()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52034840"))
    PopupViewController:addPopupView(view)
end

return DragonSkillSwitchView