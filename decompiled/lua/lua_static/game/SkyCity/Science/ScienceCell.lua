

local ScienceCell = class("ScienceCell", cc.Layer)

function ScienceCell:create()
    local cell = ScienceCell.new()
    Drequire("game.SkyCity.Science.ScienceCell_ui"):create(cell, 0)
    cell:initView()
    return cell
end

function ScienceCell:initView()
    self.ctl = require("game.SkyCity.Science.SkyCityScienceController").getInstance()

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
        elseif eventType == "ended" then
            return self:onTouchEnded(x, y)  
        end
    end

    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setSwallowsTouches(false)
end

function ScienceCell:refreshCell(data, idx)
    if idx == 0 then 
        LuaScriptGuideController:getInstance():addUI("SkyHome_Skill_1", self)
    end
    if self.m_unlockAnim ~= nil then 
        self.m_unlockAnim:removeFromParent()
    end

    self.data = data
    local icon = CCLoadSprite:createSprite(data.icon .. ".png")
    self.ui.m_iconNode:addChild(icon)

    local names = string.split(data.name,"|")
    self.ui.m_name:setString(getLang(names[1], getLang(names[2])))

    if data.level == nil then 
        data.level = 1
    end

    if data.isMaxLv then 
        self.ui.m_level:setString("Lv.Max")
        self.ui.m_level:setColor(cc.c3b(241, 232, 6))
    else
        self.ui.m_level:setString("Lv." .. data.level)
        self.ui.m_level:setColor(cc.c3b(189, 189, 189))
    end

    self.ui.m_updateTag:setVisible( false )
    self.ui.m_lock:setVisible( false )
    
    
    -- dump(data)
    if tonumber(data.withHonor) > SkyCityEntranceController:getPlayerInfo().skyCityHonor then 
        self.ui.m_honorErr:setVisible(true)
        self.ui.m_honorErrTag:setVisible(true)
        self.ui.m_lock:setVisible( true )
        self.ui.m_honorErr:setString(getLang("672481", CC_CMDITOA(data.withHonor)))
        self.canTouch = true
        self.canUpdate = false

        for i = 1, 3 do
            self.ui["m_effect_"..i]:setVisible(false)
            self.ui["m_effect_value_"..i]:setVisible(false)
        end
        return
    end

    self.ui.m_honorErrTag:setVisible(false)
    self.ui.m_honorErr:setVisible(false)

    self.canTouch = true
    self.canUpdate = true
    local effects = string.split(data.levelConfig.effect,";")
    local effectValues = string.split(data.levelConfig.effectValue,";")
    local effectNum = #effects
    if effectNum > 3 then 
        effectNum = 3
    end
    for i = 1, effectNum do
        self.ui["m_effect_"..i]:setVisible(true)
        self.ui["m_effect_value_"..i]:setVisible(true)
        self.ui["m_effect_"..i]:setString(getLang(DataController.LuaEffectController:getEffectDescStr( effects[i] )))
        self.ui["m_effect_value_"..i]:setString(DataController.LuaEffectController:getEffectFormatStr( effects[i], effectValues[i] ))
    end

    local nextLevelConfig = self.ctl:getNextLevelConfig(self.data.id, self.data.level)
    if nextLevelConfig ~= nil then 
        local strs = string.split(nextLevelConfig.useItem, ";")
        local canUpdateNextLevel = self:canUpdateToNextLevel(strs[1], strs[2])
        self.ui.m_updateTag:setVisible( canUpdateNextLevel )
    end
    
    dump(SkyCityEntranceController:getPlayerInfo().prevSkyCityHonor)
    if SkyCityEntranceController:getPlayerInfo().prevSkyCityHonor < tonumber(data.withHonor) then 
        if not self.ctl:getUnlockTag(self.data.id) then 
            local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
            local json = rootPath .. "jiesuo.json"
            local atlas = rootPath .. "sk_jiesuo.atlas"	
            self.m_unlockAnim = IFSkeletonAnimation:call("create", json, atlas)
            self.m_unlockAnim:setPosition(ccp(310, 92))
            self:addChild(self.m_unlockAnim)
            self.m_unlockAnim:setAnimation(0, "animation", true)
        end
    end
end

function ScienceCell:onTouchBegan(x, y)
    if self.canTouch and isTouchInside(self.ui.m_touchLayer, x, y) then
		self.onTouch = true
        self.m_touchPoint = ccp(x, y)
	else
		self.onTouch = false
	end
	return self.onTouch
end

function ScienceCell:onTouchEnded(x, y)
    if self.m_touchPoint==nil then return end
    if type(x)~="number" then return end
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if self.onTouch and isTouchInside(self.ui.m_touchLayer, x, y) then
		--打开升级页面
        self.ctl:openScienceUpdateView(self.data.id, self.data.level, self.canUpdate)
	end
end

function ScienceCell:canUpdateToNextLevel(id, num)
    self.useItemId = id
    --道具数量		
	local toolInfo = ToolController:call("getToolInfoForLua",tonumber(id))
	local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")

    return tonumber(cnt) >= tonumber(num)
end

return ScienceCell