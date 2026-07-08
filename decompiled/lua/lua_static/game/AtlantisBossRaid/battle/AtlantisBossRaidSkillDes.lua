--技能详情面板


local AtlantisBossRaidSkillDes = class("AtlantisBossRaidSkillDes" , 
function()
    return PopupBaseView:create()
end
)

function AtlantisBossRaidSkillDes:create(skillId)
    local view = AtlantisBossRaidSkillDes.new()
    Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidSkillDes_ui"):create(view, 0)
    if view:initView(skillId) then
        return view
    end
end

function AtlantisBossRaidSkillDes:initView(skillId)
    local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(skillId)
    self.ui.m_name:setString(getLang(config.name))
    self.ui.m_des:setString(getLang(config.des, config.para1, config.para2))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("52585052"))

    local iconSpr = CCLoadSprite:createSprite(config.icon..".png")
    if iconSpr ~= nil then 
        self.ui.m_icon:addChild(iconSpr)
    end

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_layerTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_layerTouch:setTouchEnabled(true)
     self.ui.m_layerTouch:setSwallowsTouches(false)
    return true
end

function AtlantisBossRaidSkillDes:onEnter()
    registerScriptObserver(self, self.onAndroidKeyBack, "msg.notify.keyBack.Clicked")
end

function AtlantisBossRaidSkillDes:onCloseClick()
    self:call("closeSelf")
end

function AtlantisBossRaidSkillDes:onAndroidKeyBack()
	-- self:call("closeSelf")
end

function AtlantisBossRaidSkillDes:onExit()
    unregisterScriptObserver(self, "msg.notify.keyBack.Clicked")
end

function AtlantisBossRaidSkillDes:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_layerTouch, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end
function AtlantisBossRaidSkillDes:onTouchEnded(x,y)
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 or  isTouchInside(self.ui.m_layerTouch2, x, y) then 
    	return 
    end
    self:call("closeSelf")
end

return AtlantisBossRaidSkillDes