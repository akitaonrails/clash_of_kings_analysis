

local ScienceUpdateView = class("ScienceUpdateView",
function()
    return PopupBaseView:create()
end
)

function ScienceUpdateView:create(data, nextLevelConfig, canUpdate)
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_clubshop_face")
    local view = ScienceUpdateView.new()
    Drequire("game.SkyCity.Science.ScienceUpdateView_ui"):create(view, 0)
	if view:initView(data, nextLevelConfig, canUpdate) == false then
		return nil
	end
  	return view
end

function ScienceUpdateView:initView(data, nextLevelConfig, canUpdate)
    self.ctl = require("game.SkyCity.Science.SkyCityScienceController").getInstance()
    self.data = data
    self.nextLevelConfig = nextLevelConfig

    self.ui.m_title:setString(getLang("52679933"))

    -- dump(data)
    local names = string.split(data.name,"|")
    self.ui.m_title1:setString(getLang(names[1], getLang(names[2])))
    self.ui.m_des:setString(getLang(data.des))

    self.ui.m_needHonor:setString(getLang("52679936", CC_CMDITOA(data.withHonor)))
    self.ui.m_honorOk:setVisible( tonumber(data.withHonor)<= SkyCityEntranceController:getPlayerInfo().skyCityHonor)
    self.ui.m_honorNo:setVisible( tonumber(data.withHonor) > SkyCityEntranceController:getPlayerInfo().skyCityHonor)

    self.ui.m_yaoqiu:setString(getLang("9711837"))
    self.ui.m_shuxing:setString(getLang("52630203"))
    
    local icon = CCLoadSprite:createSprite(data.icon .. ".png")
    self.ui.m_iconNode:addChild(icon)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_updateBtn, getLang("52630318")) --52630318=升级

    self:updateEffectUI(data, nextLevelConfig, false)

    if canUpdate == false then 
        self.ui.m_updateBtn:setEnabled(false)
        -- self.ui.m_buyIcon:setVisible(false)
    end
    
    LuaScriptGuideController:getInstance():addUI("SkyHome_Skill_Puw_Confirm", self.ui.m_updateBtn)
    LuaScriptGuideController:getInstance():addUI("SkyHome_Skill_Puw_Close", self.ui.m_pControlButton5)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self:initCResponseHandler()
    return true
end

---增加道具
function ScienceUpdateView:onClickAddBtn()
	if self.useItemId then		
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		PopupViewController:call("addPopupView", ItemGetMethodView:create(self.useItemId))
	end
end

function ScienceUpdateView:refreshNeedItemNumText(id, num)
    self.useItemId = id
    --道具数量		
	local toolInfo = ToolController:call("getToolInfoForLua",tonumber(id))
	local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
	self.ui.keyNumber:setColor(cnt < tonumber(num) and cc.c3b(222,25,25) or cc.c3b(255,255,255))
	self.ui.keyNumber:setString(CC_ITOA_2K(cnt).."/"..CC_CMDITOA(num))

    --道具图标
	local iconStr = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(id), "icon")..".png"
	frame = CCLoadSprite:call('getSF', iconStr)
	if frame then
		self.ui.keySprite:setSpriteFrame(frame)		
	end
	CCCommonUtilsForLua:setSpriteMaxSize(self.ui.keySprite, 45, true)
end

function ScienceUpdateView:updateEffectUI(data, nextLevelConfig, showPowerAni)
    if data.isMaxLv then 
        self.ui.m_level:setString("Lv.Max")
    else
        self.ui.m_level:setString("Lv." .. data.level)
    end

    local maxLevel = self.ctl:getScienceMaxLevelById(data.id)
    self.ui.m_leveldes:setString(data.level.."/"..maxLevel)
    self.ui.m_leveljindu:setScaleX(tonumber(data.level)/tonumber(maxLevel))

    self.ui.m_updateBtn:setEnabled(not data.isMaxLv)

    --当科技为最高等级时，nextLevelConfig为nil
    local hasNextLevel = nextLevelConfig ~= nil
    
    local effects = string.split(data.levelConfig.effect,";")
    local effectValues = string.split(data.levelConfig.effectValue,";")
    local effectNum = #effects
    if effectNum > 3 then 
        effectNum = 3
    end

    local nextEffectValues = nil
    if hasNextLevel then 
        nextEffectValues = string.split(nextLevelConfig.effectValue,";")
        local strs = string.split(nextLevelConfig.useItem, ";")
        self.m_itemData = strs
        self:refreshNeedItemNumText(strs[1], strs[2])
        self.ui.m_buyIcon:setVisible(true)
    else
        self.ui.m_buyIcon:setVisible(false)
    end

    

    for i = 1, 3 do
        self.ui["m_effect_"..i]:setVisible(false)
        self.ui["m_effect_value_"..i]:setVisible(false)
        self.ui["m_effect_value_add_"..i]:setVisible(false)
    end

    for i = 1, effectNum do
        self.ui["m_effect_"..i]:setVisible(true)
        self.ui["m_effect_value_"..i]:setVisible(true)
        self.ui["m_effect_"..i]:setString(getLang(DataController.LuaEffectController:getEffectDescStr( effects[i] )))
        self.ui["m_effect_value_"..i]:setString(DataController.LuaEffectController:getEffectFormatStr( effects[i], effectValues[i] ))

        if hasNextLevel then 
            self.ui["m_effect_value_add_"..i]:setVisible(true)
            self.ui["m_effect_value_add_"..i]:setString(DataController.LuaEffectController:getEffectFormatStr( effects[i], nextEffectValues[i]-effectValues[i] ))
        end
    end

    if PowerCtrl:getInstance():isOpenSkyCityPower() then
        local curPower = self.ctl:getSkyCitySkillPower(data.id, data.level)
        if showPowerAni then
            local subPower = curPower - self.curPower
            PowerCtrl:getInstance():showPowerAni(self, subPower)
        end
        self.curPower = curPower
    end
end

function ScienceUpdateView:onUpdateClick()
    if not self.ui.m_updateBtn:isEnabled() then
        self.ui.m_updateBtn:setEnabled(false)
        return
    end
    self.updateed = true
    local callback = function(level)
        local d = self.ctl:getScienceDataByLevel(self.data.id, level)
        local nextLevelConfig = nil
        if not d.isMaxLv then 
            nextLevelConfig = self.ctl:getScienceLevelConfig(d.id, d.level+1)
        end
        self:updateEffectUI(d, nextLevelConfig, true)

        if self.m_cresponseNode then
            self.m_cresponseNode:onResponse({
                self.ui.m_level
            }, true)
        end
    end
    self.ctl:reqScienceUpdate(self.data.id, callback)
end

function ScienceUpdateView:onCloseClick()
    self:call("closeSelf")
end

function ScienceUpdateView:onEnter()
    local function onGetToolChange( ref )
        if self.m_itemData then
            self:refreshNeedItemNumText(self.m_itemData[1], self.m_itemData[2])
        end
	end
    local handler2 = self:registerHandler(onGetToolChange)
    CCSafeNotificationCenter:registerScriptObserver(self,  handler2, "msg.tool.change")
end

function ScienceUpdateView:onExit()
    if self.updateed then 
        gNotifierCenter:trigger("SkyCityUpdateList")
    end
    CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.tool.change")
end

function ScienceUpdateView:onTishiClick()
    local view = Drequire("game.SkyCity.Science.SkyCityScienceInfoView"):create(self.data.id, self.data.level)
    PopupViewController:addPopupView(view)
end

function ScienceUpdateView:onTouchBegan( x,y )
    if touchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end
function ScienceUpdateView:onTouchMoved( x,y )
    
end
function ScienceUpdateView:onTouchEnded( x,y )
    if (not touchInside(self.ui.m_touchLayer, x, y)) and (not self.onTouch) then
        self:call("closeSelf")
    end
end

function ScienceUpdateView:initCResponseHandler()
    local params = {}
    params.moduleType = 2
    params.clickBtn = self.ui.m_updateBtn
    params.moduleType = 13
    params.requestFun = function()
        self:onUpdateClick()
        return true
    end
    params.canRequest = function()
        return self.ui.m_updateBtn:isEnabled()
    end
    self.m_cresponseNode = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(self, params)
    self.ui.m_nodeCresponseParent:addChild(self.m_cresponseNode)
end

return ScienceUpdateView