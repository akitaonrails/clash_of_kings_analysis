--[[ 
	用户buff功能，具体位置，外网开关没开过
 ]]
 local PlayerBuffIcon =
	class(
	"PlayerBuffIcon",
	function()
		return cc.Node:create()
	end
)
function PlayerBuffIcon.create(iconSize, contentSize)
	local view = PlayerBuffIcon.new()
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function PlayerBuffIcon:initView(iconSize, contentSize)
	CCLoadSprite:call("loadDynamicResourceByName", "Kingrights_face") 
	self:setContentSize(iconSize)
	self:setPosition(contentSize.width-600 , contentSize.height/2+50)
    self.m_playerBuffStatusBg = CCLoadSprite:call("createScale9Sprite", "kingrights_icon_bg.png")
	self.m_playerBuffStatusBg:setScale(0.8)
	local midPos = ccp(iconSize.width * 0.5, iconSize.height * 0.5)
	self:addChild(self.m_playerBuffStatusBg)
	self.m_playerBuffStatusBg:setPosition(midPos)

    self.m_playerBuffStatusIcon = CCLoadSprite:createSprite("kingrights_icon_bg.png")
    self.m_playerBuffStatusIcon:setScale(0.64)
	self:addChild(self.m_playerBuffStatusIcon)
	self.m_playerBuffStatusIcon:setPosition(midPos)
    local lblBg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
    lblBg:setContentSize(cc.size(120, 24))
    lblBg:setPosition(cc.p(midPos.x, midPos.y - 42))
    self:addChild(lblBg)
    self.m_playerBuffStatusLbl = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    self.m_playerBuffStatusLbl:setPosition(cc.p(midPos.x, midPos.y - 42))
	self:addChild(self.m_playerBuffStatusLbl)

    local TimeLimitBuffManager = require("game.TimeLimitBuff.TimeLimitBuffManager").getInstance()
	local nowBuffData = TimeLimitBuffManager:getNowShowBuffInfo()
	self.nowBuffData = nowBuffData or {}

    if TimeLimitBuffManager:getPlayerBuffStatus() and not table.isNilOrEmpty(nowBuffData) then
		local sficon = CCLoadSprite:call("getSF", nowBuffData.icon .. ".png")
		if sficon then
			self.m_playerBuffStatusIcon:setSpriteFrame(sficon)
		end
	
		local sfbg = CCLoadSprite:call("getSF", "kingrights_icon_bg.png")
		if sfbg then
			self.m_playerBuffStatusBg:setSpriteFrame(sfbg)
		end
	
		if nowBuffData.type == 3 then -- 领地压制
			self.m_playerBuffStatusLbl:setString(getLang(nowBuffData.title))
		else
			local now = WorldController:call("getInstance"):call("getTime")
			self.m_playerBuffStatusLbl:setString(CC_SECTOA(math.max(0, (nowBuffData.endTime - now)/1000)))
		end
	end

	return true
end

function PlayerBuffIcon:updateEvent()
	if self.nowBuffData.type ~= 3 then
		local now = WorldController:call("getInstance"):call("getTime")
		self.m_playerBuffStatusLbl:setString(CC_SECTOA(math.max(0, (self.nowBuffData.endTime - now)/1000)))
	end
end

function PlayerBuffIcon:touchEvent()
    --玩家状态
	local view = Drequire("game.TimeLimitBuff.PlayerBuffView").create()
	PopupViewController:addPopupView(view)
end
return PlayerBuffIcon
