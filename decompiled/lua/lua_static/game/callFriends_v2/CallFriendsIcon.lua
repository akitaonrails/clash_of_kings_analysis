--@Description: 
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-04-30 17:58:49

local CallFriendsIcon = class("CallFriendsIcon",cc.Node)

local CallFriendsIcon = class("CallFriendsIcon", function() return cc.Node:create() end)
local CALL_FRIENDS_V2_ACT_ID = "57540" --总召回活动id

function CallFriendsIcon.create(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", CALL_FRIENDS_V2_RES.MAIN)
    local view = CallFriendsIcon.new() --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end
    return false
end

function CallFriendsIcon:initView(nodeSize, contentSize)  --view初始化函数    
    
    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)

    --icon
    self.m_icon = getSafeSprite("icon_returninvite.png", "dragonBattleBtn.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    self.m_icon:setScale(0.8)
    self:addChild(self.m_icon)
    self.m_icon:setZOrder(-999)
    self:addChild(bg)

    --倒计时
    local timeNode = cc.Node:create()
	self:addChild(timeNode)
	timeNode:setPosition(cc.p(nodeSize.width*0.5, 0))
	local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
	bg:setContentSize(cc.size(136, 24))
	timeNode:addChild(bg)
	local label = cc.LabelBMFont:create("","Arial_Bold_Border.fnt")
    if label ~= nil then
        label:setScale(0.6)
        label:setColor(cc.c3b(255,255,255))
	    self.m_timeLabel = label
        timeNode:addChild(label)
    end
    local act = ActivityController:call("getInstance"):call("getActObj", CALL_FRIENDS_V2_ACT_ID)
    if act then        
        self.act_endTime = tonumber(act:getProperty("endTime"))
    else
        self.act_endTime = 0        
    end

    -- 红点 begin
	self.m_redDotNode = cc.Node:create()
	self.m_redDotNode:setPosition(cc.p(72, 72))
	self:addChild(self.m_redDotNode, 1)

	local redDotSprite = CCLoadSprite:call("createSprite", "mail_unread_Icon.png")
	redDotSprite:setScale(0.5)
	self.m_redDotNode:addChild(redDotSprite)

	self.m_redDotLabel = cc.Label:createWithSystemFont("", "Helvetica", 15, cc.size(0, 0))
	self.m_redDotNode:addChild(self.m_redDotLabel)
    -- 红点 end
    
    
    self.controller = require("game.callFriends_v2.CallFriendsMainController"):getInstance()
    self:onSceneChanged()
    self:updateRedDot()
    self.beHide = false
    return true
end

function CallFriendsIcon:setHideValue(ref)
    if not ref then
        return
    end    
    self.beHide = ref:getValue() == 1
end

function CallFriendsIcon:onEnter()
    registerScriptObserver(self,self.setHideValue,"update_preview_info_node")
    registerScriptObserver(self,self.updateRedDot, CALL_FRIENDS_MAIN_NOTIFI.UPDATE_RED)
end

function CallFriendsIcon:onExit()
    unregisterScriptObserver(self,"update_preview_info_node")
    unregisterScriptObserver(self, CALL_FRIENDS_MAIN_NOTIFI.UPDATE_RED)
end

function CallFriendsIcon:onSceneChanged()    
    if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN then
        if self:checkCanShow() then
            self:setVisible(true)
        else
            self:setVisible(false)
        end
    else
        self:setVisible(false)
    end
end

function CallFriendsIcon:touchEvent()
    local view = Drequire("game.callFriends_v2.CallFriendsMainView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function CallFriendsIcon:checkCanShow()
    if self.controller:isOpen() then
        return true
    else
        local _icon_cfg = { iconName = "game.callFriends_v2.CallFriendsIcon", iconType = 2, order = 2.2 }
        UiCompoentControoller.getIconEvent():emit({icon_cfg = _icon_cfg, eventType = "destroy"})
        return false
    end
end

--小红点显示
function CallFriendsIcon:updateRedDot()
    if not self.controller:isOpen() then
        return
    end

	local redDotNum = self.controller:getRedDotNum()
	-- 更新 UI
	if redDotNum > 0 then
		self.m_redDotNode:setVisible(true)
		self.m_redDotLabel:setString(tostring(redDotNum))
	else
		self.m_redDotNode:setVisible(false)
	end
end

function CallFriendsIcon:checkRedPotVisible( )
    if not self.controller:isOpen() then
        return false
    end
    return self.controller:getRedDotNum() > 0
end

function CallFriendsIcon:updateEvent()
    if self:isVisible() then
        if self.m_timeLabel then
            local lessTime = self.act_endTime - getTimeStamp()
            if lessTime >= 0 then
                self.m_timeLabel:setString(format_time(lessTime))
            else
                self.m_timeLabel:getParent():setVisible(false)
            end
        end
    end
end

return CallFriendsIcon