local DragonSkillChangeCell_New = class("DragonSkillChangeCell_New", function()
        return cc.Layer:create()
    end
)
DragonSkillChangeCell_New.__index = DragonSkillChangeCell_New

local Drequire = Drequire
------------------------------------------ DragonSkillChangeCell_New Start --------------------------------------------

function DragonSkillChangeCell_New:create(idx)
	local view = DragonSkillChangeCell_New.new()
    Drequire("game.NewDragon.DragonSkillChangeCell_New_ui"):create(view)
	if view:initView() == false then
		return nil
	end
  	return view
end

function DragonSkillChangeCell_New:initView()
    MyPrint("DragonSkillChangeCell_New:initView")
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    return true
end

function DragonSkillChangeCell_New:refreshCell(info, idx)
    self.uuid = info.uuid
    self.dragonUuid = info.dragonUuid
    self.rootView = info.rootView
    self.specialCnt = info.specialCnt
    dump(info,"DragonSkillChangeCell_New")
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", info.uuid)
    if skillInfo == nil then
        return
    end

    local boost_condition_str = ""

    if info.boost_condition ~= nil and info.boost_condition ~= "" then 
        boost_condition_str = _lang("139246")
    end

    self.clickArea = info.clickArea
    local skillItemId = skillInfo:call("getItemId")
    MyPrint("DragonSkillChangeCell_New:setData skillItemId is "..tostring(skillItemId))
    local pic = CCCommonUtilsForLua:call("getIcon", skillItemId)
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 70, true)
    local quality = CCCommonUtilsForLua:call("getPropById", skillItemId, "quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 70, true)
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(sprBg)
    self.ui.m_picNode:addChild(spr)

    local str = CCCommonUtilsForLua:call("getNameById", skillItemId).." Lv."..tostring(skillInfo:call("getLevel")).."\n"
    local descDialog = CCCommonUtilsForLua:call("getPropById", skillItemId, "desc")
    local descNum = DragonController:getDragonSkillDescValue(skillItemId, skillInfo:call("getLevel"))
    str = str..getLang(descDialog, tostring(descNum))..boost_condition_str
    self.ui.m_desLabel:setString(str)
    local cost = CCCommonUtilsForLua:call("getPropById", skillItemId, "learn_gold")
    self.ui.m_goldLabel:setString(cost)
    if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") < tonumber(cost) then
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_replace, true)
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_replace, false)
    end
end

function DragonSkillChangeCell_New:onEnter()
end

function DragonSkillChangeCell_New:onExit()
end

function DragonSkillChangeCell_New:onTouchBegan(x, y)
    if touchInside(self.clickArea, x, y) and touchInside(self.ui.m_replace, x, y) then
        return true
    end
end

function DragonSkillChangeCell_New:onTouchMoved(x, y)
end

function DragonSkillChangeCell_New:onTouchEnded(x, y)
    if touchInside(self.clickArea, x, y) and touchInside(self.ui.m_replace, x, y) then
        local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
        if dragonInfo == nil then
            return
        end
        local dragonLevel = dragonInfo:call("getLevel")

        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.rootView.curSkill)
        if skillInfo == nil then
            return
        end
        local skillId = skillInfo:call("getItemId")
        local skillType = tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "type"))
        if skillType == 2 then -- 特殊技能不能更换
            LuaController:flyHint("", "", getLang("164828"))
            return
        end

        local index = skillInfo:call("getIndex")
        local special = skillInfo:call("getSpecialFlag")
        local skillQuality = skillInfo:call("getQuality")
        local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.dragonUuid, index)
        if dragonLevel < skillUnlockLevel then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("164832"))
            return
        end

        local cost = CCCommonUtilsForLua:call("getPropById", skillId, "learn_gold")
        if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") < tonumber(cost) then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("104912"))
            return
        end


        local curInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
        local curQuality = curInfo:call("getQuality")
        -- if curQuality > skillQuality then
        --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("165255"))
        --     return
        -- end

        local curSpecial = curInfo:call("getSpecialFlag")
        -- 判断特殊技能是否达到数量上限
        if self.specialCnt > 0 and curSpecial == 1 and special ~= 1 then
            LuaController:flyHint("", "", getLang("164830"))
            return
        end

        DragonController:call("replaceDragonSkill", self.rootView.curSkill, self.uuid, self.dragonUuid)
    end
end

return DragonSkillChangeCell_New







