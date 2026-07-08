--[[ 
	限时buff功能，感觉外网没有开启过
 ]]
 local TimeLimitBuffIcon =
	class(
	"TimeLimitBuffIcon",
	function()
		return cc.Node:create()
	end
)
function TimeLimitBuffIcon.create(iconSize, contentSize)
	local view = TimeLimitBuffIcon.new()
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function TimeLimitBuffIcon:initView(iconSize, contentSize)
	self:setContentSize(iconSize)
	self:setPosition(contentSize.width - 500 , contentSize.height)
	self.m_timeLimitBuffBg = CCLoadSprite:call("createScale9Sprite", "new_iconBg.png")
	self:addChild(self.m_timeLimitBuffBg)
	self.m_timeLimitBuffBg:setPosition(ccp(iconSize.width * 0.5, iconSize.height * 0.5))
	self.m_timeLimitBuffBg:setScale(0.7)
	self.m_timeLimitBuffAniNode = cc.Node:create()
	self:addChild(self.m_timeLimitBuffAniNode)
	self.m_timeLimitBuffAniNode:setPosition(ccp(iconSize.width * 0.5, iconSize.height * 0.5))
	-- self.m_timeLimitBuffBg:setScale(0.8)

	local utils = cc.FileUtils:getInstance()
	local wpath = utils:getWritablePath()
	local dpath = wpath .. "dresource/"
	local json = dpath .. "skeleton.json"
	local atlas = dpath .. "sk_TimeLimitBuffCell_face.atlas"
	local aniName = "animation"

	if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then 
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if self.animationObj then 
			self.animationObj:setPosition(0,-20)
			self.m_timeLimitBuffAniNode:addChild(self.animationObj)
			self.animationObj:setAnimation(0, tostring(aniName), false)
		end
	end
	return true
end

function TimeLimitBuffIcon:touchEvent()
    local view = Drequire("game.TimeLimitBuff.TimeLimitBuffView").create()
	PopupViewController:addPopupView(view)
end
return TimeLimitBuffIcon
