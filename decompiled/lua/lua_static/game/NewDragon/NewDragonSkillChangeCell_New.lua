local NewDragonSkillChangeCell_New = class("NewDragonSkillChangeCell_New", function()
        return cc.Layer:create()
    end
)
NewDragonSkillChangeCell_New.__index = NewDragonSkillChangeCell_New

local Drequire = Drequire
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
------------------------------------------ NewDragonSkillChangeCell_New Start --------------------------------------------
local MAX_STAR = 6
function NewDragonSkillChangeCell_New:create(idx)
	local view = NewDragonSkillChangeCell_New.new()
    Drequire("game.NewDragon.NewDragonSkillChangeCell_New_ui"):create(view)
	if view:initView() == false then
		return nil
	end
  	return view
end

function NewDragonSkillChangeCell_New:initView()
    MyPrint("NewDragonSkillChangeCell_New:initView")
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function NewDragonSkillChangeCell_New:refreshCell(info, idx)
    self.uuid = info.uuid
    self.dragonUuid = info.dragonUuid
    self.rootView = info.rootView
    self.specialCnt = info.specialCnt
    self.fromModel = info.fromModel
    self.parent = info.parent

    self.ui.m_spr9Selected:setVisible(info.isSelected)
    -- self.m_switch = true
    -- dump(info,"NewDragonSkillChangeCell_New")
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", info.uuid)
    if skillInfo == nil then
        return
    end

    self.clickArea = info.clickArea
    local skillItemId = skillInfo:call("getItemId")
    MyPrint("NewDragonSkillChangeCell_New:setData skillItemId is "..tostring(skillItemId))
    local pic = CCCommonUtilsForLua:call("getIcon", skillItemId)
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 96, true)
    local quality = CCCommonUtilsForLua:call("getPropById", skillItemId, "quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 100, true)
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(sprBg)
    self.ui.m_picNode:addChild(spr)
    self.skillName = CCCommonUtilsForLua:call("getNameById", skillItemId)
    local str = self.skillName.." Lv."..tostring(skillInfo:call("getLevel")).."\n"
    local descDialog = CCCommonUtilsForLua:call("getPropById", skillItemId, "desc")
    local descNum = DragonController:getDragonSkillDescValue(skillItemId, skillInfo:call("getLevel"), true, true)
    
    local num = tostring(descNum)
    local descStr = getLang(descDialog, tostring(descNum))
    local strenLevel = skillInfo:call("getStrenLevel")
    local skillLevel = skillInfo:call("getLevel")
    local buffTbl = DragonActiveSkillManager.getInstance():processStrenBuff(skillItemId) or {}
    if #buffTbl ~= 0 then
        local currentBuff = buffTbl[strenLevel]
        local str_line = ""        
        for k,v in pairs(currentBuff or {}) do
            if k == descDialog then
                local showPer = string.find(descNum,"%%") and "%" or ""
                descNum = string.gsub(descNum,"%%","")
                v = string.gsub(v,"%%","")
                local value = (tonumber(descNum) or 0) +(tonumber(v) or 0)
                descStr = getLang(descDialog, tostring(value)..showPer)
                num = tostring(value)..showPer
            end
        end
    end

    str = str
    self.ui.m_desLabel:setString(str)
    local cost = self:getCost(skillItemId)
    local skillId = skillInfo:call("getItemId")
    local skillDesc = DragonController:getDragonSkillDesc(getLang(descDialog), num, skillId)
    self.ui.m_skillDesc:setString(skillDesc)
    -- self.ui.m_skillDesc:setString(descStr)
    -- self.ui.m_goldLabel:setString(cost)
    -- if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") < tonumber(cost) then
    --     CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_replace, true)
    -- else
    --     CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_replace, false)
    -- end

    --战斗力
    local power = DragonController:getDragonSkillPower(skillId, strenLevel, skillLevel)
    self.ui.m_lblPower:setString(CC_CMDITOA(power))
    self.ui.m_nodePower:setVisible(power > 0)

    self.ui.m_sprNode:removeAllChildren()
    self.ui.m_strengthLabel:setString("")
    self.ui.m_strenStarBG:setVisible(false)     
    local tmp = ""
    self.ui.m_skillStrengthNode:setVisible(true)  
    if strenLevel > 0 then
        local boost_level = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillItemId, "boost_level") --最高强化等级
        local maxStrenLv = tonumber(boost_level)
        local advanced_level = tonumber(luaXmlController:getPropByIdGroup("dragon_skill", skillItemId, "advanced_level"))
        local maxStarNodeNum = DragonSkillUtils.getAdvancedLevelUIStar(advanced_level) or maxStrenLv
        for i = 1, MAX_STAR do
            local starBg = self.ui['m_starBg'..i]
            starBg:setVisible(i <= maxStarNodeNum)
        end
        self.ui.m_strenStarBG:setVisible(true)   
        tmp = " Lv"..strenLevel
        self.ui.m_strengthLabel:setString(getLang("139247",tmp))  
        --self.ui.m_sprNode:setPositionX(self.ui.m_strengthLabel:getContentSize().width + 170)
        --self.ui.m_strenStarBG:setPositionX(self.ui.m_sprNode:getPositionX())
        DragonSkillUtils.setProgressTimer(strenLevel,maxStrenLv,maxStarNodeNum,self.ui.m_sprNode)
    end

    local dragonSkillSuitId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillItemId, "dragon_skill_suit_id")
    local dragonSkillSuitIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillItemId, "dragon_skill_suit_icon")
    if dragonSkillSuitId ~= nil and dragonSkillSuitId ~= "" then
        self.ui.m_nodeSuit:setVisible(true)
        self.ui.m_sprSuit:setSpriteFrame(CCLoadSprite:call("loadResource", dragonSkillSuitIcon .. ".png"))
    else
        self.ui.m_nodeSuit:setVisible(false)
    end

    self.ui.m_headNode:removeAllChildren()

    if self.fromModel then
        -- self.ui.m_goldLabel:setVisible(false)
        -- self.ui.m_goldSp:setVisible(false)
        -- self.ui.m_replaceLabel:setPositionY(0)

        local dragonInfo = DragonController:call("getDragonInfoByUuid",self.dragonUuid)

        if skillInfo and dragonInfo then
            local ownerId = skillInfo:call("getOwnerId")
            local dragonId = dragonInfo:call("getBaseId")
            if ownerId ~= "" and ownerId ~= dragonId then
                local circle = CCLoadSprite:call("createSprite", "circle_bg_l.png")
                self.ui.m_headNode:addChild(circle)
                CCCommonUtilsForLua:setSpriteMaxSize(circle, 48, true)  
                
                local head = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", ownerId, "head_icon")
                local pic = CCLoadSprite:call("createSprite", head .. ".png")
                self.ui.m_headNode:addChild(pic)
                CCCommonUtilsForLua:setSpriteMaxSize(pic, 38, true)
            end
        end
    end
end

function NewDragonSkillChangeCell_New:getCost(skillItemId)
    local cost = CCCommonUtilsForLua:call("getPropById", skillItemId, "learn_gold")
    local fix = CCCommonUtilsForLua:call("getEffectValueByNum", 6250)
    if  fix > 0 then
        local baseValue = cost
        local checkValue = math.max(0, baseValue * (1 - fix/100))
        cost = math.floor(checkValue)
    end
    return cost
end

-- function NewDragonSkillChangeCell_New:switchChange( params )
--     local tbl = dictToLuaTable(params)
--     Dprint('abcddde NewDragonSkillChangeCell_New:switchChange',tbl.type)
--     if tonumber(tbl.type) == 1 then 
--         self.m_switch = false
--     elseif tonumber(tbl.type) == 2 then
--         self.m_switch = true
--     end
-- end

function NewDragonSkillChangeCell_New:onEnter()
    -- registerScriptObserver(self, self.switchChange, "on_click_upgrade_switch")
    -- registerScriptObserver(self, self.switchChange, "on_click_skill_change_switch")
end

function NewDragonSkillChangeCell_New:onExit()
    -- unregisterScriptObserver(self, "on_click_upgrade_switch")
    -- unregisterScriptObserver(self, "on_click_skill_change_switch")
end

function NewDragonSkillChangeCell_New:onTouchBegan(x, y)
    self.touchMoved = false
    self.touchx = x
    self.touchy = y
    if touchInside(self.clickArea, x, y) and touchInside(self.ui.m_s9Bg, x, y) and self.parent and self.parent:isVisible() then
        return true
    end
    return false
end

function NewDragonSkillChangeCell_New:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function NewDragonSkillChangeCell_New:onTouchEnded(x, y)   
    if self.touchMoved then
        return
    end

    if touchInside(self.clickArea, x, y) and touchInside(self.ui.m_s9Bg, x, y) and self.parent and self.parent:isVisible() then
        CCSafeNotificationCenter:postNotification("msg_dragon_skill_selected", CCString:create(self.uuid))
    end
    --     local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
    --     if dragonInfo == nil then
    --         return
    --     end
    --     local dragonLevel = dragonInfo:call("getLevel")
    --     local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid )
    --     if skillInfo == nil then
    --         return
    --     end
    --     local skillId = skillInfo:call("getItemId")        
    --     local skillType = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "type"))
    --     if skillType == 2 then -- 特殊技能不能更换
    --         LuaController:flyHint("", "", getLang("164828"))
    --         return
    --     end

    --     local index = skillInfo:call("getIndex")
    --     local special = skillInfo:call("getSpecialFlag")
    --     local skillQuality = skillInfo:call("getQuality")
    --     local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.dragonUuid, index)
    --     if dragonLevel < skillUnlockLevel then
    --         CCCommonUtilsForLua:call("flyHint", "", "", getLang("164831"))
    --         return
    --     end

    --     -- local cost = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "learn_gold")
    --     local cost = self:getCost(skillId)
    --     if not self.fromModel then
    --         if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") < tonumber(cost) then
    --             CCCommonUtilsForLua:call("flyHint", "", "", getLang("104912"))
    --             return
    --         end
    --     end


    --     local curInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    --     local curQuality = curInfo:call("getQuality")

    --     local curSpecial = curInfo:call("getSpecialFlag")
    --     -- 判断特殊技能是否达到数量上限
    --     if self.specialCnt > 0 and curSpecial == 1 and special ~= 1 then
    --         LuaController:flyHint("", "", getLang("164830"))
    --         return
    --     end

    --     local function fun()
    --         self.rootView.replaceSkill = self.uuid

    --         if self.fromModel then
    --             self.rootView.modelData = nil

    --             local passer = CCDictionary:create()
    --             passer:setObject(CCString:create(self.dragonUuid), "dragonUuid")
    --             passer:setObject(CCString:create(self.uuid), "replaceUuid")
    --             passer:setObject(CCString:create(self.rootView.curSkill), "uuid")
    --             CCSafeNotificationCenter:postNotification("msg.skillSwitch.replace", passer)
    --         else
    --             DragonController:call("replaceDragonSkill", self.rootView.curSkill, self.uuid, self.dragonUuid)
    --         end
    --     end
    --     local sourceSkillName = self.rootView.skillName
    --     local targetSkillName = self.skillName

    --     if self.fromModel then
    --         fun()
    --     else
    --         YesNoDialog:call("showButtonAndGold", getLang("4200156",targetSkillName,sourceSkillName), cc.CallFunc:create(fun),getLang("4200157"),tonumber(cost))
    --     end
    -- end
end

return NewDragonSkillChangeCell_New







