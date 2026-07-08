local DragonUpgradeSuccessView = class("DragonUpgradeSuccessView", function() return PopupBaseView:create() end)
DragonUpgradeSuccessView.__index = DragonUpgradeSuccessView

function DragonUpgradeSuccessView:create(params)
	local view = DragonUpgradeSuccessView.new()
	Drequire("game.NewDragon.NewDragon_V2.DragonUpgradeSuccessView_ui"):create(view,1)
	if view:initView(params) then
		return view
	end
end

function DragonUpgradeSuccessView:initView(params)
	-- dump(params,"hxq params is")
	local tbl = dictToLuaTable(params)

	self.m_uuid = tbl.uuid
	-- dump(self.m_uuid,"hxq uuid is")


	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y) 
        elseif eventType == "moved" then
        	return self:onTouchMoved(x,y)
        else     
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.ui.m_btn:setTouchEnabled(true)
	self:setData()
	self:showSkillInfo()
	return true
end

function DragonUpgradeSuccessView:setData()
	self.ui.m_titleLabel:setString(getLang("4200155"))

	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
	if dragonInfo == nil then
	    return
	end
	local level = dragonInfo:call("getLevel")
	self.ui.m_lvLabel:setString("Lv."..level)
	local itemId = dragonInfo:call("getItemId")
	local upLevelItemId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "upLevelItemId")

	local plusValue
	local dialog
	--攻击力  
    local temp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "attack"))
    temp = (temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)) + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhance)

    local tempUp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", upLevelItemId, "attack"))
    tempUp = (tempUp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)) * (1 + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhance) / 100)
    dialog = getLang("164988")
    plusValue = tostring(temp - tempUp)
    self.ui.m_powLabel:setString(dialog)
    if temp - tempUp > 0 then
    	self.ui.m_powNumLabel:setString(tostring(temp))--.." +"..plusValue
        local postitionX = self.ui.m_powNumLabel:getContentSize().width +self.ui.m_powNumLabel:getPositionX()
        self.ui.m_powNumLabel2:setString(" +"..plusValue)
        self.ui.m_powNumLabel2:setPositionX(postitionX)
    else
    	self.ui.m_powNumLabel:setString(tostring(temp))
    end
    --攻击范围
    temp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "att_distance"))
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", upLevelItemId, "att_distance"))
    dialog = getLang("164989")
    plusValue = tostring(temp - tempUp)

    self.ui.m_attacklLabel:setString(dialog)
    if temp - tempUp > 0 then
    	self.ui.m_attackNumLabel:setString(tostring(temp))--.." +"..plusValue)
        local postitionX = self.ui.m_attackNumLabel:getContentSize().width +self.ui.m_attackNumLabel:getPositionX()
        self.ui.m_attackNumLabel2:setString(" +"..plusValue)
        self.ui.m_attackNumLabel2:setPositionX(postitionX)

    else
    	self.ui.m_attackNumLabel:setString(tostring(temp))
    end

    --暴击几率
    temp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "crit_rate"))
    temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", upLevelItemId, "crit_rate"))
    tempUp = tempUp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
    dialog = getLang("164990")
    plusValue = tostring(temp - tempUp)

    self.ui.m_critRateLabel:setString(dialog)
    if temp - tempUp > 0 then
    	self.ui.m_critRateNumLabel:setString(tostring(temp))--.." +"..plusValue)
        local postitionX = self.ui.m_critRateNumLabel:getContentSize().width +self.ui.m_critRateNumLabel:getPositionX()
        self.ui.m_critRateNumLabel2:setString(" +"..plusValue)
        self.ui.m_critRateNumLabel2:setPositionX(postitionX)
    else
    	self.ui.m_critRateNumLabel:setString(tostring(temp))
    end

    --暴击伤害
    temp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "crit_damage"))
    temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritDamageEnhance)
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", upLevelItemId, "crit_damage"))
    tempUp = tempUp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
    dialog = getLang("164991")
    plusValue = tostring(temp - tempUp)

    self.ui.m_critlLabel:setString(dialog)
    if temp - tempUp > 0 then
    	self.ui.m_critNumLabel:setString(tostring(temp))--.." +"..plusValue)
        local postitionX = self.ui.m_critNumLabel:getContentSize().width +self.ui.m_critNumLabel:getPositionX()
        self.ui.m_critNumLabel2:setString(" +"..plusValue)
        self.ui.m_critNumLabel2:setPositionX(postitionX)
    else
    	self.ui.m_critNumLabel:setString(tostring(temp))
    end
    
    --友好度上限
    temp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "friendship"))
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", upLevelItemId, "friendship"))
    dialog = getLang("164994")
    plusValue = tostring(temp - tempUp)
    self.ui.m_talantlLabel:setString(dialog)
    if temp - tempUp > 0 then
    	self.ui.m_talantNumLabel:setString(tostring(temp))--.." +"..plusValue)
        local postitionX = self.ui.m_talantNumLabel:getContentSize().width +self.ui.m_talantNumLabel:getPositionX()
        self.ui.m_talantNumLabel2:setString(" +"..plusValue)
        self.ui.m_talantNumLabel2:setPositionX(postitionX)
    else
    	self.ui.m_talantNumLabel:setString(tostring(temp))
    end
end

function DragonUpgradeSuccessView:showSkillInfo()
	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local level = dragonInfo:call("getLevel")
    local dragonSkill = dragonInfo:call("getSkill")
    local skillTable = string.split(dragonSkill, "|")
    local nextSkillLevel = 0
    local nextSkillUuid = ""
    for i=1,#skillTable do
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skillTable[i])
        if skillInfo ~= nil then
            local index = skillInfo:call("getIndex")
            local unLockLv = DragonController:call("getDragonSkillUnlockLevel", self.m_uuid, index)
            if unLockLv > level then
                if nextSkillLevel == 0 then
                    nextSkillLevel = unLockLv
                    nextSkillUuid = skillTable[i]
                end

                if unLockLv < nextSkillLevel then
                    nextSkillLevel = unLockLv
                    nextSkillUuid = skillTable[i]
                end
            end
        end
    end

    self.ui.m_skillNode:setVisible(false)
    if nextSkillLevel > 0 and nextSkillUuid ~= "" then
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", nextSkillUuid)
        if skillInfo == nil then
            return
        end
        local skillId = skillInfo:call("getItemId")
        self.ui.m_skillNode:setVisible(true)
        local skillId = skillInfo:call("getItemId")
        self.ui.m_skillNode:setVisible(true)
        if nextSkillLevel == level + 1 then
            self.ui.m_skillName:setString(getLang("164449", CCCommonUtilsForLua:call("getNameById", skillId)))
        elseif nextSkillLevel > level + 1 then
            self.ui.m_skillName:setString(getLang("164479", CCCommonUtilsForLua:call("getNameById", skillId), tostring(nextSkillLevel - level)))
        end

        local descDialog = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "desc")
        MyPrint("descDialog ", descDialog)
        local descNum = DragonController:getDragonSkillDescValue(skillId, skillInfo:call("getLevel"))
        self.ui.m_skillDesc:setString(getLang(descDialog,  tostring(descNum)))

        local pic = CCCommonUtilsForLua:call("getIcon", skillId)
        local sf = CCLoadSprite:call("getSF", pic)
        if sf == nil then
            pic = "dragon_skill_1.png"
        end

        local spr = CCLoadSprite:call("createSprite", pic)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 150, true)
        
        local quality = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "quality"))
        local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", quality)
        local sprBg = CCLoadSprite:call("createSprite", colorBg)
        CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 150, true)
        self.ui.m_iconNode:removeAllChildren()
        -- self.ui.m_iconNode:addChild(sprBg)
        self.ui.m_iconNode:addChild(spr)
    end
    self.ui.m_skillAllTIps:setString("")
    if not self.ui.m_skillNode:isVisible() then
        self.ui.m_skillAllTIps:setString(getLang("164604"))
    end
end

function DragonUpgradeSuccessView:onTouchBegan( x,y )
	return true
end

function DragonUpgradeSuccessView:onTouchMoved( x,y )
	-- body
end

function DragonUpgradeSuccessView:onTouchEnded(x,y)
end

function DragonUpgradeSuccessView:onRewardBtnClick()
	-- CCSafeNotificationCenter:postNotification("msg_dragon_refresh_view")
    CCSafeNotificationCenter:postNotification("msg_dragon_upgrade_success")
	self:call("closeSelf")
end




return DragonUpgradeSuccessView