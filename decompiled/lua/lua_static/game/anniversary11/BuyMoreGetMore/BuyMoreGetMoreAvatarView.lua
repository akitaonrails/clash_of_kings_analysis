local Utils = Drequire('game.formationTrain.utils.Utils')
local BuyMoreGetMoreAvatarView = class("BuyMoreGetMoreAvatarView", PopupBaseView)

function BuyMoreGetMoreAvatarView:create(info, cfg, name) 
    local view = BuyMoreGetMoreAvatarView.new()
    Drequire("game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreAvatarView_ui"):create(view, 1)
    if view:initView(info, cfg, name) == false then
        return nil
    end
    return view
end

function BuyMoreGetMoreAvatarView:initView(info, cfg, name)
    self.ui.m_titleLabel:setString(getLang(name))
    local paramsTbl = string.split(cfg,",")
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(paramsTbl[1], cfg)
    self.ui.m_nodeAvatar:addChild(avatarShow)
    avatarShow:setScale(tonumber(paramsTbl[4]))
    
    avatarShow:setPosition(tonumber(paramsTbl[2]), tonumber(paramsTbl[3]))
    
    LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_nodeItem, 70, self.ui.m_lbName, self.ui.m_lbNum, nil, true)
    self.ui.m_lbNum:setPositionX(self.ui.m_lbName:getPositionX() + self.ui.m_lbName:getContentSize().width + 10)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    return true
end

function BuyMoreGetMoreAvatarView:onEnter()
    
end

function BuyMoreGetMoreAvatarView:onExit()
    
end

function BuyMoreGetMoreAvatarView:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function BuyMoreGetMoreAvatarView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onCloseBtnClick()
end

function BuyMoreGetMoreAvatarView:onCloseBtnClick(  )
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:call("closeSelf")
end

return BuyMoreGetMoreAvatarView