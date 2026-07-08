--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    回归服 回归邀请入口                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerInviteIcon = class("BackServerInviteIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteIcon.create(iconSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "Backserver_face")
	local obj = ActivityController:call("getInstance"):call("getActObj", "57703")

	local m_startTime = nil
	if obj and obj:getProperty("startTime") then
		m_startTime = tonumber(obj:getProperty("startTime"))
	end
	if m_startTime==nil or m_startTime == 0 or getTimeStamp() < m_startTime then
		return false
	end

	local m_endTime = nil
	if obj and obj:getProperty("endTime") then
		m_endTime = tonumber(obj:getProperty("endTime"))
	end
	if m_startTime==nil or m_endTime == 0 or getTimeStamp() > m_endTime then
		return false
	end

    local view = BackServerInviteIcon.new(iconSize)
	view.leftTime = m_endTime - getTimeStamp()
	if view:initView(iconSize, contentSize) then
		return view
	end
end

 --[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteIcon:initView(iconSize, contentSize)
	self:setContentSize(iconSize)
    CCLoadSprite:call("doResourceByCommonIndex", 2, true)
    CCLoadSprite:call("loadDynamicResourceByName", "Backserver_face")
    local spr = CCLoadSprite:call("createSprite", "Common666_new_iconBg_BG.png")
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    spr:setPosition(cc.p(iconSize.width / 2, iconSize.height /2))
	self:addChild(spr)

	local sprBg = CCLoadSprite:call("createSprite", "backServerInviteIcon.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 80, true)
    sprBg:setAnchorPoint(cc.p(0.5, 0.5))
    sprBg:setPosition(cc.p(iconSize.width / 2, iconSize.height /2))
	self:addChild(sprBg)

    local timeNode = cc.Node:create()
	self:addChild(timeNode)
	timeNode:setPosition(cc.p(iconSize.width*0.5, 0))
	local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
	bg:setContentSize(cc.size(136, 24))
	timeNode:addChild(bg)
	-- local label = cc.Label:createWithSystemFont(CC_SECTOA(self.leftTime), "Helvetica", 18, cc.size(0.0,0))
	local label = cc.Marquee:create()
	label:setAnchorPoint(cc.p(0.5, 0.5))
    label:setFontSize(16)
	label:setContentSize(cc.size(136, 24))
	self.timeLabel = label
	timeNode:addChild(label)

    self.entry = scheduleLuaScriptFunc(self, self.updateLeftTime)

	-- 一个图标飞入动画，当玩家第一次拍脸显示界面的时候，关闭后发送 BackServerInviteViewLoginPopClose 播放此拍脸动画
	local function playFlyAnimation()
		CCSafeNotificationCenter:unregisterScriptObserver(self, "BackServerInviteViewLoginPopClose")
	
		local pic = CCLoadSprite:call("createSprite","backServerInviteIcon.png")
		self:addChild(pic)
		pic:setPosition(ccp(300,200))
		
		local moveto = cc.MoveTo:create(0.5, cc.p(40,40))
		local scaleTo = cc.ScaleTo:create(0.5,0.1)
		local callFunc = cc.CallFunc:create(function ( ... )
				-- body
				 pic:removeFromParent()
		end)
		local sequence = cc.Sequence:create(moveto,callFunc)
		pic:runAction(cc.Spawn:create(scaleTo,sequence))
	end
	local handler = self:registerHandler(playFlyAnimation)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "BackServerInviteViewLoginPopClose")
    return true
end

 --[[********************************************************************************************
 * updateTime -- 更新倒计时                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteIcon:updateLeftTime()
	if self.leftTime >= 86400 then 
		local day = math.floor(self.leftTime / 86400 )
		self.timeLabel:setString(day.."day")
	else
		self.timeLabel:setString(CC_SECTOA(self.leftTime))
	end
	
	self.leftTime = self.leftTime - 1
	if self.leftTime ~= nil and self.leftTime <= 0 and self.entry ~= nil then 
		unscheduleLuaScriptFunc(self.entry)
        local config = {iconName = "game.activity.backserver.invite.BackServerInviteIcon", iconType = 2, order = 2.04, alone = 1}
            UiCompoentControoller.getIconEvent():emit({icon_cfg = config, eventType = "destroy"}) 
        return
	end
end

 --[[********************************************************************************************
 * touchEvent -- 点击触发                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteIcon:touchEvent()
	local view = Drequire("game.activity.backserver.invite.BackServerInviteView"):create()
	PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * onSceneChanged -- 场景切换                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteIcon:onSceneChanged(sceneId)
	self:setVisible(sceneId ~= SCENE_ID_WORLD)
end

function BackServerInviteIcon:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "BackServerInviteViewLoginPopClose")
end

return BackServerInviteIcon