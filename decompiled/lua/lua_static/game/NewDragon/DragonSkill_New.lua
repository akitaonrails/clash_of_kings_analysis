local DragonSkill_New = class("DragonSkill_New", function()
        return cc.Layer:create()
    end
)
DragonSkill_New.__index = DragonSkill_New


local Drequire = Drequire
local skillExpTable = CCCommonUtilsForLua:getGroupByKey("dragon_skill_exp")
------------------------------------------ DragonSkill_New Start --------------------------------------------

function DragonSkill_New:create(params, viewSzie)
    DEBUG_TIME_BEGIN("DragonSkill_New")
	local view = DragonSkill_New.new()
    Drequire("game.NewDragon.DragonSkill_New_ui"):create(view, 0, viewSzie)
	if view:initView(params) == false then
		return nil
	end
    DEBUG_TIME_END("DragonSkill_New")
  	return view
end

function DragonSkill_New:initView(params)
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_SCIENCE)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.m_uuid = params.uuid
    self.expEatPro = 1.0
    local dataConfig = DragonController:call("getDragonDataConfig")
    if #dataConfig >= 13 then
        self.expEatPro = tonumber(dataConfig[13])
    end

    self.selectSkill = {}
    self.curSkill = ""
    self:onClickUpgradeSwitch()
    self.ui:onClickUpgradeSwitch()

    return true
end

function DragonSkill_New:refreshView()--3.x 秒
    DEBUG_TIME_BEGIN("DragonSkill_New:refreshView")
    MyPrint("DragonSkill_New:refreshView")
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    self.m_overExp = false
    self.m_willHaveExp = 0
    self.ui.m_willProgress:setScaleX(0)
    self.selectSkill = {}
    -- self.curSkill = ""
    self.ui.m_powerText:setString(getLang("164430", CC_CMDITOA(dragonInfo:call("getPower"))))
    self.ui.m_skillTitle:setString(getLang("164852", CCCommonUtilsForLua:call("getNameById", dragonInfo:call("getBaseId"))))

    local dragonSkill = dragonInfo:call("getSkill")
    MyPrint("dragonSkill ", dragonSkill)
    local skillTable = string.split(dragonSkill, "|")
    dump(skillTable,"skillTable")
    local data = {}
    for i=1,#skillTable do
        data[#data + 1] = {uuid = skillTable[i], dragonUuid = self.m_uuid, rootView = self}
    end
    self.ui:setTableViewDataSource("m_pTableView36", data)
    self:refreshSkillInfo()
    DEBUG_TIME_END("DragonSkill_New:refreshView")
end

function DragonSkill_New:generateUpgradeData()
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.curSkill)
    local nowSkillid = ""
    if skillInfo ~= nil then
        local skillUuid = skillInfo:call("getUuid")
        local itemId = skillInfo:call("getItemId")
        local quality = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "quality"))
        local skillUuid = skillInfo:call("getUuid")
        local born = CCCommonUtilsForLua:call("getPropById", itemId, "born_dragon")
        local level = skillInfo:call("getLevel")
        nowSkillid = itemId
    end
   -- dump(skillInfo,"self,dragon skill")
    self.upgradeData = {}
    self.tmpTabSkillData = {}
    self.tabBastSkillUuid = {}

    local boost_condition_id = CCCommonUtilsForLua:call("getPropById", nowSkillid, "boost_condition")
    if boost_condition_id ~= nil  then 
        MyPrint("boost_condition_data =",boost_condition_id,"and curent skill id =",nowSkillid)
    end
    local totalDragonSkill = DragonController:call("getDragonSkillTotalUuid")
    for i=1,#totalDragonSkill do
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", totalDragonSkill[i])
        if skillInfo ~= nil then
            local state = skillInfo:call("getState")
            local itemId = skillInfo:call("getItemId")
            local quality = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "quality"))
            local skillUuid = skillInfo:call("getUuid")
            local born = CCCommonUtilsForLua:call("getPropById", itemId, "born_dragon")
            local level = skillInfo:call("getLevel")
            local boost_id = ""
            if tostring(itemId) == tostring(boost_condition_id) then 
                boost_id = boost_condition_id
            end
            if skillUuid ~= self.curSkill and DragonSkillState.Idle == tonumber(state) and born == "" then
                table.insert(self.upgradeData, {uuid = skillUuid, dragonUuid = self.m_uuid ,quality = quality, clickArea = self.ui.m_pTableView32, rootView = self, itemId = itemId, level = level,boost_condition = boost_id})
                
                if self.tmpTabSkillData[itemId] ~= nil then
                    if self.tmpTabSkillData[itemId].quality < quality then
                        self.tmpTabSkillData[itemId] = {quality = quality, level = level}
                    elseif self.tmpTabSkillData[itemId].quality == quality then
                        if self.tmpTabSkillData[itemId].level < level then
                            self.tmpTabSkillData[itemId] = {quality = quality, level = level}
                        elseif self.tmpTabSkillData[itemId].level == level then
                            --最好的技能有多个的时候怎么办？
                            self.tabBastSkillUuid[itemId] = self.tabBastSkillUuid[itemId]+1
                        end
                    end
                else
                    self.tmpTabSkillData[itemId] = {quality = quality, level = level}
                    self.tabBastSkillUuid[itemId] = 1
                end 
            end
        end
    end
    if #self.upgradeData > 0 then
        function sort(a,b)
            if a.quality == b.quality then
                if tonumber(a.itemId) == tonumber(b.itemId) then
                    return a.level < b.level
                else
                    return tonumber(a.itemId) < tonumber(b.itemId)
                end
            else
                return a.quality < b.quality
            end
        end
        table.sort(self.upgradeData, sort)
        self.ui:setTableViewDataSource("m_pTableView32", self.upgradeData)
        self.ui.m_pNode29:setVisible(false)
        self.ui.m_upgradeNode:setVisible(true)
    else
        self.ui.m_noSkillTip:setString(getLang("165023"))
        self.ui.m_pNode29:setVisible(true)
        self.ui.m_upgradeNode:setVisible(false)
    end
end

function DragonSkill_New:generateReplaceData()
    MyPrint("DragonSkill_New:generateReplaceData")
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local dragonBaseId = dragonInfo:call("getBaseId")
    local dragonSkillTable = string.split(dragonInfo:call("getSkill"), "|")
    local dragonSkillItemTable = {}
    local specialCnt = 0
    for i=1,#dragonSkillTable do
        local info = DragonController:call("getDragonSkillInfoByUuid", dragonSkillTable[i])
        if info ~= nil then
            local itemId = info:call("getItemId")
            local special = info:call("getSpecialFlag")
            if special == 1 then
                specialCnt = specialCnt + 1
            end
            table.insert(dragonSkillItemTable, itemId)
        end     
    end
    data = {}
    local nowSkillid = ""
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.curSkill)
    if skillInfo ~= nil then 
        nowSkillid =  skillInfo:call("getItemId")
    end
    local boost_condition_id = CCCommonUtilsForLua:call("getPropById",  nowSkillid, "boost_condition")
    if boost_condition_id ~= nil then 
        MyPrint("boost_condition_data =",boost_condition_id,"and curskill id =",nowSkillid)
    end
    local totalDragonSkill = DragonController:call("getDragonSkillTotalUuid")
    for i=1,#totalDragonSkill do
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", totalDragonSkill[i])
        if skillInfo ~= nil then
            local state = skillInfo:call("getState")
            local skillItemId = skillInfo:call("getItemId")
            local belongId = CCCommonUtilsForLua:call("getPropById", skillItemId, "skill_learn_object")
            local quality = tonumber(CCCommonUtilsForLua:call("getPropById", skillItemId, "quality"))
            local find = false
            local boost_id = ""
            for i=1,#dragonSkillItemTable do
                if dragonSkillItemTable[i] == skillItemId then
                    find = true
                    break
                end
            end

            if tostring(skillItemId) == tostring(boost_condition_id) then 
                boost_id = boost_condition_id
            end
            if find == false or skillItemId == self.curSkill then
                if DragonSkillState.Idle == tonumber(state) then
                    if belongId == "all" then
                        table.insert(data, {uuid = totalDragonSkill[i], dragonUuid = self.m_uuid ,quality = quality, clickArea = self.ui.m_pTableView33, rootView = self, specialCnt = specialCnt,boost_condition = boost_id})
                    else
                        if dragonBaseId ~= "" and string.find(belongId, dragonBaseId) ~= nil then
                            table.insert(data, {uuid = totalDragonSkill[i], dragonUuid = self.m_uuid ,quality = quality, clickArea = self.ui.m_pTableView33, rootView = self, specialCnt = specialCnt,boost_condition = boost_id})
                        end
                    end
                end
            end
        end
    end
    if #data > 0 then
        function sort(a,b)
            return a.quality > b.quality
        end
        table.sort(data, sort)
        MyPrint("DragonSkill_New:generateReplaceData set tableView data")
        self.ui:setTableViewDataSource("m_pTableView33", data)
        self.ui.m_pNode29:setVisible(false)
    else
        self.ui.m_noSkillTip:setString(getLang("165022"))
        self.ui.m_pNode29:setVisible(true)
    end
end

function DragonSkill_New:onClickUpgrade()
    if self.curSkill == "" or table_is_empty(self.selectSkill) then
        return
    end

    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end
    local dragonLevel = dragonInfo:call("getLevel")

    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.curSkill)
    if skillInfo == nil then
        return
    end

    local index = skillInfo:call("getIndex")
    local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.m_uuid, index)
    if dragonLevel < skillUnlockLevel then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164832"))
        return
    end

    local bestSkillNum = {}
    local marterial = {}
    for k,v in pairs(self.selectSkill) do
        marterial[#marterial + 1] = k

        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(k))
        if skillInfo ~= nil then
            local skItemId = skillInfo:call("getItemId")
            if self.tmpTabSkillData[skItemId] ~= nil then
                local level = skillInfo:call("getLevel")
                local quality = skillInfo:call("getQuality")
                if self.tmpTabSkillData[skItemId].level == level and self.tmpTabSkillData[skItemId].quality == quality then
                    if bestSkillNum[skItemId] ~= nil then
                        bestSkillNum[skItemId] = bestSkillNum[skItemId]+1
                    else
                        bestSkillNum[skItemId] = 1
                    end
                end
                
            end
        end
        
    end

    local strInfo = ""
    local selNum = 0
    for k,v in pairs(bestSkillNum) do
        if self.tabBastSkillUuid[k] ~= nil and self.tabBastSkillUuid[k] == v then
            if selNum == 3 then
                selNum = selNum + 1
                break
            else
                if selNum == 0 then
                    strInfo = strInfo.."["..CCCommonUtilsForLua:call("getNameById", k).." Lv."..tostring(self.tmpTabSkillData[k].level).."]"
                else
                    strInfo = strInfo..",["..CCCommonUtilsForLua:call("getNameById", k).." Lv."..tostring(self.tmpTabSkillData[k].level).."]"
                end
                selNum = selNum + 1
            end
        end
    end

    if selNum > 0 then
        local function confirmFunc()
            DragonController:call("upgradeDragonSkill", self.curSkill, marterial)
        end
        local tips = getLang("139105", strInfo)
        if selNum > 3 then
            tips = getLang("139106", strInfo)
        end
        local view = YesNoDialog:show(tips, confirmFunc)
        YesNoDialog:showCancelButton(view)
    else
        DragonController:call("upgradeDragonSkill", self.curSkill, marterial)
    end

end

function DragonSkill_New:onClickGet()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:addPopupView(ItemGetMethodView:create(211132))
end

function DragonSkill_New:onClickSkillList()
    local viewSize = self:getContentSize()
    local view = Drequire("game.NewDragon.DragonSkillList_New"):create(viewSize)
    self:addChild(view)
end

function DragonSkill_New:handleSkillSelect(ref)
    MyPrint("DragonSkill_New:handleSkillSelect")
    if ref == nil then
        return
    end

    self.curSkill = ref:getCString()
    MyPrint("DragonSkill_New:handleSkillSelect DragonManager.curSkill is "..self.curSkill)
    self:refreshSkillInfo()
end

function DragonSkill_New:refreshSkillInfo()
    MyPrint("DragonSkill_New:refreshSkillInfo")

    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end
    local dragonLevel = dragonInfo:call("getLevel")

    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.curSkill)
    if skillInfo == nil then
        return
    end

    local tag = 1234
    local skillId = skillInfo:call("getItemId")
    local skillLevel = skillInfo:call("getLevel")
    local strenLevel = skillInfo:call("getStrenLevel")
    local descDialog = CCCommonUtilsForLua:call("getPropById", skillId, "desc")
    local descNum = DragonController:getDragonSkillDescValue(skillId, skillLevel)
    local maxLevel = tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "maxlv"))
    local nextNum = DragonController:getDragonSkillDescValue(skillId, skillLevel + 1)
    local maxNum = DragonController:getDragonSkillDescValue(skillId, maxLevel)
    self.ui.m_skillDesc:setString(getLang(descDialog, tostring(descNum)))

    self.ui.m_label_base:removeChildByTag(tag)
    self.ui.m_skillAddDesc:setVisible(false)
    
    local can_strength = ""
    local strength_desc = ""
    local boost_level = CCCommonUtilsForLua:call("getPropById", skillId, "boost_level")
    local desc_data = CCCommonUtilsForLua:call("getPropById", skillId, "boost_effect_desc")
    if desc_data ~= "" and boost_level ~= "" then 
        local tmp = ""
        if strenLevel > 0 then 
            tmp = " Lv"..strenLevel
            can_strength = "<c F9AD29ff>(".._lang_1("139247",tmp)..")"
        else
            can_strength = "<c d70000ff>(".._lang("139246")..")"
        end
       
        local str_strengthen = ""
        local desc_list = string.split(desc_data,"|")
        local unLockIndex = 0
        for k,v in pairs(desc_list) do 
            local per_data = string.split(v,";")
            if per_data[1] ~= nil and per_data[2] ~= nil and per_data[3] ~= nil then 
                local level = per_data[1]
                local key   = per_data[2]
                local value = per_data[3]
                local str_line = ""
                if strenLevel >= tonumber(level)  then 
                    MyPrint("unLockIndex",unLockIndex)
                    if unLockIndex == 1 then --解锁2
                        str_line = "<s 15><c e69f16ff >".. _lang_1(key,value).."\n"
                    else --解锁1
                        str_line = "<s 15><c 21a010ff >".. _lang_1(key,value).."\n"
                    end
                    unLockIndex = unLockIndex+1
                else
                    str_line = "<s 15><c 7b7b7bff>".. _lang_1(key,value).."<c d70000ff>".."  (".._lang_1("139248",level)..")".."\n"
                end
                strength_desc = strength_desc..str_line
            end
        end
    end
    local ifhy_str = IFHyperlinkText:call("create",strength_desc,cc.size(450,0))
    if ifhy_str ~= nil then 
        self.ui.m_label_base:addChild(ifhy_str)
        ifhy_str:setAnchorPoint(cc.p(0,1))
        ifhy_str:setTag(tag)
    end
    --165135
    self.ui.m_skillNameNode:removeAllChildren()
    local str = "<s 20><c ffe6afff>"..CCCommonUtilsForLua:call("getNameById", skillId).." Lv."..tostring(skillLevel)..can_strength
    local index = skillInfo:call("getIndex")
    local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.m_uuid, index)
    if dragonLevel < skillUnlockLevel then
        str = str.."<c d70000ff> ("..getLang("165135")..")"
    end
    local dateLabel = IFHyperlinkText:call("create",str,cc.size(300,0),true,false)
    dateLabel:setAnchorPoint(cc.p(0.5,0.5))
    self.ui.m_skillNameNode:addChild(dateLabel)

    local totalExp = 1
    local quality = tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "quality"))
    for key,value in pairs(skillExpTable) do
        if tonumber(value.quality) == quality and tonumber(value.level) == skillLevel then
            totalExp = tonumber(value.exp)
            break
        end
    end
    self.ui.m_skillDescEx:setString("")
    if skillLevel < maxLevel then
        local str = getLang("164450", getLang(descDialog, tostring(nextNum)))
        str = str.."\n"..getLang("167020", getLang(descDialog, tostring(maxNum)))
        self.ui.m_skillDescEx:setString(str)
    end

    local pro = 0
    local willPro = 0
    local exp = skillInfo:call("getExp")
    if totalExp > 0 then
        pro = exp / totalExp
        willPro = (exp + self.m_willHaveExp) / totalExp
    end
    pro = math.min(1, pro)
    willPro = math.min(1, willPro)
    self.ui.m_curProgress:setScaleX(pro)
    self.ui.m_willProgress:setScaleX(willPro)
    self.ui.m_progressLabel:setString(tostring(exp).."/"..tostring(totalExp))

    if boost_level ~= "" then 
        MyPrint("boost_level =",boost_level)
        self.ui.m_skillAddDesc:setString(_lang("139249"))
        self.ui.m_skillAddDesc:setVisible(true)
        -- self.ui.m_skillAddEx:setString(strength_desc)
    else
        self.ui.m_skillAddDesc:setVisible(false)
        self.ui.m_skillAddEx:setVisible(false)
    end
    self:generateUpgradeData()
    -- self:generateReplaceData()
    
end

function DragonSkill_New:handleCanSelect(ref)
    MyPrint("DragonSkill_New:handleCanSelect")
    if ref == nil then
        return
    end

    local skillUuid = ref:getCString()
    local addSkillInfo = DragonController:call("getDragonSkillInfoByUuid", skillUuid)
    if addSkillInfo == nil then
        return
    end

    local addExp = addSkillInfo:call("getTotalExp") * self.expEatPro

    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.curSkill)
    if skillInfo == nil then
        return
    end

    local totalExp = 1
    local quality = tonumber(CCCommonUtilsForLua:call("getPropById", skillInfo:call("getItemId"), "quality"))
    local level = skillInfo:call("getLevel")
    for key,value in pairs(skillExpTable) do
        if tonumber(value.quality) == quality and tonumber(value.level) == level then
            totalExp = tonumber(value.exp)
            break
        end
    end
    if skillInfo:call("getExp") + self.m_willHaveExp + addExp >= totalExp then
        if self.m_overExp == false then
            self.m_overExp = true
        else
            LuaController:flyHint("", "", getLang("164835"))
            return
        end
    end
    self.selectSkill[skillUuid] = 1
    CCSafeNotificationCenter:call("postNotification", "dragonSkill_cell_change", CCString:create(skillUuid))
    self.m_willHaveExp = self.m_willHaveExp + addExp
    local pro = 0
    if totalExp > 0 then
        pro = (skillInfo:call("getExp") + self.m_willHaveExp) / totalExp
        pro = math.min(1, pro)
    end
    self.ui.m_willProgress:setScaleX(pro)
    self.ui.m_progressLabel:setString(tostring(skillInfo:call("getExp") + self.m_willHaveExp).."/"..tostring(totalExp))
end

function DragonSkill_New:handleDeselect(ref)
    if ref == nil then
        return
    end
    self.ui.m_selected:setVisible(false)
    local skillUuid = ref:getCString()
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.curSkill)
    if skillInfo == nil then
        return
    end
    local totalExp = 1
    local quality = tonumber(CCCommonUtilsForLua:call("getPropById", skillInfo:call("getItemId"), "quality"))
    for key,value in pairs(skillExpTable) do
        if tonumber(value.quality) == quality and tonumber(value.level) == skillInfo:call("getLevel") then
            totalExp = tonumber(value.exp)
            break
        end
    end
    if skillUuid == "all" then
        self.m_willHaveExp = 0
        self.selectSkill = {}
        self.m_overExp = false
        self.ui.m_willProgress:setScaleX(0)
        self.ui.m_progressLabel:setString(tostring(skillInfo:call("getExp")).."/"..tostring(totalExp))
        return
    end

    local addSkillInfo = DragonController:call("getDragonSkillInfoByUuid", skillUuid)
    if addSkillInfo == nil then
        return
    end

    local addExp = addSkillInfo:call("getTotalExp") * self.expEatPro

    if self.selectSkill[skillUuid] ~= nil then
        self.selectSkill[skillUuid] = nil
        self.m_willHaveExp = self.m_willHaveExp - addExp
        self.m_willHaveExp = math.max(0, self.m_willHaveExp)
        if skillInfo:call("getExp") + self.m_willHaveExp < totalExp then
            self.m_overExp = false
        end
    end
    
    local pro = 0
    if totalExp > 0 then
        pro = (skillInfo:call("getExp") + self.m_willHaveExp) / totalExp
        pro = math.min(1, pro)
    end
    self.ui.m_willProgress:setScaleX(pro)
    self.ui.m_progressLabel:setString(tostring(skillInfo:call("getExp") + self.m_willHaveExp).."/"..tostring(totalExp))
end

function DragonSkill_New:onClickUpgradeSwitch()
    self.ui.m_noSkillTip:setString(getLang("165023"))
end

function DragonSkill_New:onClickChangeSwitch()
    self.ui.m_noSkillTip:setString(getLang("165022"))
    self:generateReplaceData()
end

function DragonSkill_New:selectAll(flag)
    if flag then -- 全选
        for i=1,#self.upgradeData do
            if self.upgradeData[i].quality < 3 then
                CCSafeNotificationCenter:call("postNotification", "dragonSkill_cell_select", CCString:create(self.upgradeData[i].uuid))
            end
        end
    else -- 取消全选
        CCSafeNotificationCenter:call("postNotification", "dragonSkill_cell_deselect", CCString:create("all"))
    end
end

function DragonSkill_New:onEnter()
    MyPrint("DragonSkill_New:onEnter")
    registerScriptObserver(self, self.refreshView, "dragonSkill_refresh_view")
    registerScriptObserver(self, self.handleSkillSelect, "dragonSkillIconCell_selected")
    registerScriptObserver(self, self.handleDeselect, "dragonSkill_cell_deselect")
    registerScriptObserver(self, self.handleCanSelect, "dragonSkill_cell_select")
    self:refreshView()
end

function DragonSkill_New:onExit()
    unregisterScriptObserver(self, "dragonSkill_refresh_view")
    unregisterScriptObserver(self, "dragonSkillIconCell_selected")
    unregisterScriptObserver(self, "dragonSkill_cell_deselect")
    unregisterScriptObserver(self, "dragonSkill_cell_select")
    self.curSkill = nil
    self.selectSkill = nil
end

function DragonSkill_New:onTouchBegan(x, y)
    return true
end

function DragonSkill_New:onTouchMoved(x, y)
end

function DragonSkill_New:onTouchEnded(x, y)
    if touchInside(self.ui.m_select, x, y) or touchInside(self.ui.m_selectTouchNode, x , y) then
        self.ui.m_selected:setVisible(not self.ui.m_selected:isVisible())
        self:selectAll(self.ui.m_selected:isVisible())
    end
end

return DragonSkill_New







