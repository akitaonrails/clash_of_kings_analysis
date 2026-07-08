local CiviMiracleSkillNode = class("CiviMiracleSkillNode",
	function()
		return cc.Node:create()
	end
)

local SOLO_SKILL = 1
local ALLI_SKILL = 2

-- 指向性技能 <--> 奔袭
local Long_Range_Raid = "30434006"

function CiviMiracleSkillNode:create( )
	local node = CiviMiracleSkillNode.new()
	Drequire("game.allianceTerritory.civiMiracle.CiviMiracleSkillNode_ui"):create(node)
	if node:initNode() then
		return node
	end
end

function CiviMiracleSkillNode:initNode( ... )
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton1, getLang("250058"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton2, getLang("250058"))

	self.ui.m_titleLabel1:setString(getLang("250071"))
	self.ui.m_titleLabel2:setString(getLang("250072"))
	
    self.civiManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
    self.cmdHelper = require("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper")

    self:refreshSkills()

	return true
end

function CiviMiracleSkillNode:refreshSkills()
    self.soloSkills = {}
    self.alliSkills = {}

    local function select1(cell)
        --wtf 刷新的时候重新赋值 不然拖着拖着lastSoloCell和lastAlliCell会改变 = =
        if self.soloSkillId == cell:getSkillId() then
            self.lastSoloCell = cell
            return true
        else
            return false
        end
    end
    
    local function select2(cell)
        if self.alliSkillId == cell:getSkillId() then
            self.lastAlliCell = cell
            return true
        else
            return false
        end
    end

    local generalInfo = GlobalData:call("getSelfGeneralInfo")   

    local skillInfos = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "wonders_skill"))
    for k, v in ipairs4ScatteredT(skillInfos) do
        if atoi(v.category) == GENERAL_SKILL_TYPE then
            table.insert(self.soloSkills, { id = v.id, skillType = SOLO_SKILL, skillId = v.skill, selectCb = select1 })
        else
            table.insert(self.alliSkills, { id = v.id, skillType = ALLI_SKILL, skillId = v.id, selectCb = select2 })
        end
    end

    for k, v in ipairs(self.soloSkills) do
        self.soloSkills[k].unlockByStar = self.civiManager.isSoloSkillActive(v.id)
        self.soloSkills[k].unlockByTalent = false
        if generalInfo then
             self.soloSkills[k].unlockByTalent = generalInfo:call("checkHaveStudy", v.skillId, generalInfo:getProperty("curMapIdx"))
        end
        self.soloSkills[k].unlock = v.unlockByTalent and v.unlockByStar
    end

    for k, v in ipairs(self.alliSkills) do
        self.alliSkills[k].unlock = self.civiManager.isAlliSkillActive(v.id)
    end


    local function sort(sk1, sk2)
        if sk1.unlock == false and sk2.unlock == true then
            return false
        elseif sk1.unlock == true and sk2.unlock == false then
            return true
        else
            if sk2.id < sk1.id then
                return true
            else
                return false
            end
        end
    end

    table.sort(self.soloSkills, sort)
    table.sort(self.alliSkills, sort)

    self.ui:setTableViewDataSource("m_listTableView1", self.soloSkills)
    self.ui:setTableViewDataSource("m_listTableView2", self.alliSkills)

    self.soloSkillId = nil
    self.alliSkillId = nil

    if self.lastSoloCell then
        self.lastSoloCell:unSelect()
    end

    if self.lastAlliCell then
        self.lastAlliCell:unSelect()
    end
    
    self.lastSoloCell = self.ui.m_listTableView1:cellAtIndex(0)
    self.lastAlliCell = self.ui.m_listTableView2:cellAtIndex(0)

    if self.lastSoloCell then
        self:tableCellTouched(self.ui.m_listTableView1, self.lastSoloCell)
    end

    if self.lastAlliCell then
        self:tableCellTouched(self.ui.m_listTableView2, self.lastAlliCell)
    end
end

function CiviMiracleSkillNode:refreshBtn()
    Dprint("self.unlockByTalent", self.unlockByTalent, self.unlockByStar)

    if self.unlockByTalent == false then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton1, getLang("169854"))
        self.ui.m_useButton1:setEnabled(true)
    elseif self.unlockByStar == false then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton1, getLang("169854"))
        self.ui.m_useButton1:setEnabled(true)
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton1, getLang("250058"))
        self.ui.m_useButton1:setEnabled(true)
    end

    if self.alliUnlock == false then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton2, getLang("169854"))
        self.ui.m_useButton2:setEnabled(true)
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton2, getLang("250058"))
        self.ui.m_useButton2:setEnabled(true)
    end
end

function CiviMiracleSkillNode:reqDataFromServer()
    self.cmdHelper.getAllianceCiviSkill()
end

function CiviMiracleSkillNode:onEnter()
	self:reqDataFromServer()
end

function CiviMiracleSkillNode:onExit( ... )
	-- body
end

function CiviMiracleSkillNode:tableCellTouched(tab, cell)
    if cell then
        local id = cell:getId()
        local skillType = cell:getSkillType()

        local skillName = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_skill", tostring(id), "name")
        local skillDesc = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_skill", tostring(id), "desc")
        local skillBase = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_skill", tostring(id), "base")

        if skillType == SOLO_SKILL then
            if self.lastSoloCell then
                self.lastSoloCell:unSelect()
            end

            self.soloSkillId = cell:getSkillId()
            self.unlockByStar = cell:getUnlockByStar()
            self.unlockByTalent = cell:getUnlockByTalent()
            
            self.lastSoloCell = cell
            
            --策划需求
            self.ui.m_desLabel11:setString(getLang(skillName) .. "+1")
            self.ui.m_desLabel12:setString(getLang(skillDesc, skillBase))
        elseif skillType == ALLI_SKILL then
            if self.lastAlliCell then
                self.lastAlliCell:unSelect()
            end

            self.alliSkillId = cell:getSkillId()
            self.alliUnlock = cell:getUnlock()
            self.lastAlliCell = cell

            self.ui.m_desLabel21:setString(getLang(skillName))
            self.ui.m_desLabel22:setString(getLang(skillDesc, skillBase))
        end

        cell:select()

        self:refreshBtn()
    end
end

function CiviMiracleSkillNode:onUseButton1Click()
    if self.soloSkillId then
        if self.unlockByStar == false then
            local tid = self.lastSoloCell:getId()
            self:gotoStarMap(SOLO_STAR_TYPE, tid)
        elseif self.unlockByTalent == false then
            self:gotoTalentTree()
        else
            self.cmdHelper.useSingleCiviSkill(self.soloSkillId)
        end
    end
end

function CiviMiracleSkillNode:onUseButton2Click( )
	if self.alliSkillId then
        if self.alliUnlock == false then
            self:gotoStarMap(ALLIANCE_STAR_TYPE, self.alliSkillId)
        else
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local allianceInfo = playerInfo:getProperty("allianceInfo")
            local rank = allianceInfo:getProperty("rank")
            if rank < 4 then
                YesNoDialog:show(getLang("137704"))
                return
            end

            if self.alliSkillId == Long_Range_Raid then
                local view = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleFindCityView"):create(self.alliSkillId)
                PopupViewController:addPopupView(view)
            else
                self.cmdHelper.useAllianceCiviSkill(self.alliSkillId)
            end
        end
    end
end


function CiviMiracleSkillNode:gotoStarMap(starType, skillId)
    local dict = CCDictionary:create()
    local starId = self.civiManager.getStarIdBySkillId(skillId)

    local finalType = starType
    if self.civiManager.soloStars[starId] then
        local maxLv = atoi(self.civiManager.soloStars[starId].maxLv)
        if maxLv == 0 then
            finalType = ALLIANCE_STAR_TYPE
        end
    end

    dict:setObject(CCString:create(tostring(finalType)), "starType")
    dict:setObject(CCString:create(starId), "starId")
    CCSafeNotificationCenter:postNotification("civiMiracle.showStarMap", dict)
end

function CiviMiracleSkillNode:gotoTalentTree( ... )
    local generalInfo = GlobalData:call("getSelfGeneralInfo")
    if nil == generalInfo then
        return
    end
     
    local from = CCCommonUtilsForLua:call("getPropById", self.soloSkillId, "source")
    if from == "1" or from == "" then
        local isLua = CCCommonUtilsForLua:isFunOpenByKey("general_skill_new") -- 改为新的开关控制，启用lua代码 -- CCCommonUtilsForLua:call("isTestPlatformAndServer", "general_skill_list_view")
        if isLua then
            local t = {}
            t.abilityId = generalInfo:call("getAbilityBySkillId", self.soloSkillId, generalInfo:getProperty("curMapIdx"))
            t.skillId = self.soloSkillId
            PopupViewController:call("removeAllPopupView")
            onFireEvent("open_GeneralSkillListPopUpView", t)
        else
            -- openPopViewInLua
            local dic = CCDictionary:create()
            dic:setObject(CCString:create("GeneralSkillListPopUpView"), "name")
            dic:setObject(CCString:create(generalInfo:call("getAbilityBySkillId", self.soloSkillId, generalInfo:getProperty("curMapIdx"))), "abilityId")
            dic:setObject(CCString:create(self.soloSkillId), "skillId")
            PopupViewController:call("removeAllPopupView")
            LuaController:call("openPopViewInLua", dic)
        end
    elseif from == "2" then
        PopupViewController:call("removeAllPopupView")
        local dict = CCDictionary:create() 
        dict:setObject(CCString:create("ScienceListView"), "name")
        LuaController:call("openPopViewInLua", dict)
    end
end

return CiviMiracleSkillNode