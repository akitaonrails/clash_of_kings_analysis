local NewServerBuffCell = class("NewServerBuffCell",
    function()
        return cc.Layer:create()
    end
)
NewServerBuffCell.__index = NewServerBuffCell
function NewServerBuffCell:create(idx)
    local ret = NewServerBuffCell.new()
    Drequire("game.activity.NewServerBuff.NewServerBuffCell_ui"):create(ret)
    ret:initView()
    return ret
end

function NewServerBuffCell:initView()
	--加进度条头上的光效
	self.m_headParticleNode = cc.Node:create()
	for i = 1, 3 do
		local path = string.format("Loading_%d", i)
		local particle = ParticleController:call("createParticle", path)
		self.m_headParticleNode:addChild(particle)
	end
	self.ui.m_barNode:addChild(self.m_headParticleNode)
	self.m_headParticleNode:setTag(100)

	self._timeScheduler = nil
end

function NewServerBuffCell:refreshCell(info , idx)
	if info.name then
		self.ui.m_nameTxt:setString(getLang(info.name))
	end

	if info.desc then
		local desc = string.gsub(getLang(info.desc), "{0}%%", "")
		self.ui.m_descTxt:setString(desc)
		if 1 == info.type then 				--0表示百分比，1表示绝对值
			self.ui.m_descTxt2:setString(info.percent)
		else
			self.ui.m_descTxt2:setString(info.percent .. "%")
		end
		self.ui.m_descTxt2:setPositionX(self.ui.m_descTxt:getPositionX() + self.ui.m_descTxt:getContentSize().width + 5)
		self.ui.m_timeTxt:setColor(cc.c3b(249, 243, 227))
	end

	if info.color then
		local colorBgPath = CCCommonUtilsForLua:call("getToolBgByColor", info.color)
		local iconBg = CCLoadSprite:call("createSprite", colorBgPath)
		if iconBg then
			self.ui.m_iconNode:addChild(iconBg)
			CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 92, true)
		end
	end

	if info.icon then
		local iconPath = info.icon and info.icon .. ".png"
		local iconSpr = CCLoadSprite:call("createSprite", iconPath)
		if iconSpr then
			self.ui.m_iconNode:addChild(iconSpr)
			CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, 92, true)
		end
	end

	if self._timeScheduler then
		self:getScheduler():unscheduleScriptEntry(self._timeScheduler)
	end
	local worldTime = GlobalData:call("getTimeStamp")
	self._endTime = info.endTime
	self._startTime = info.startTime

	if -1 == self._endTime then
		self:setOverOrPermanent(false)
	elseif info.endTime / 1000 - worldTime > 0 then
		self.ui.m_barNode:setVisible(true)
		self.ui.m_infoTxt:setVisible(false)
		self.ui.m_receiveGlow:setVisible(true)
		self:updateProgressBar()
		self._timeScheduler = self:getScheduler():scheduleScriptFunc(function(dt) self:updateProgressBar() end, 1, false)
	else
		self:setOverOrPermanent(true)
	end
end

function NewServerBuffCell:updateProgressBar()
	local worldTime = GlobalData:call("getTimeStamp")
	local leftTime = self._endTime / 1000 - worldTime
	local totalTime = (self._endTime - self._startTime) / 1000
	local percent = leftTime / totalTime
	if percent <= 0 then
		self:setOverOrPermanent(true)
		self:getScheduler():unscheduleScriptEntry(self._timeScheduler)
		self._timeScheduler = nil
	else
		self.ui.m_progress:setScaleX(percent)
		self.ui.m_timeTxt:setString(getLang("105805", format_time(leftTime)))
		self.ui.m_receiveGlow:setVisible(true)

		local px = 0 --进度条头上的光效位置
		px = self.ui.m_progress:getPositionX() + (self.ui.m_progress:getContentSize().width * percent)
		self.m_headParticleNode:setPositionX(px)
		if leftTime < 60 * 60 * 2 then
			self.ui.m_timeTxt:setColor(cc.c3b(255, 0, 0))
		end
	end
end

function NewServerBuffCell:setOverOrPermanent(isOver)
	self.ui.m_barNode:setVisible(false)
	self.ui.m_infoTxt:setVisible(true)
	self.ui.m_receiveGlow:setVisible(not isOver)
	if isOver then
		self.ui.m_infoTxt:setString(getLang("660802")) 		--已结束
		self.ui.m_infoTxt:setColor(cc.c3b(255, 0, 0))
	else
		self.ui.m_infoTxt:setString(getLang("660801")) 		--永久有效
		self.ui.m_infoTxt:setColor(cc.c3b(0, 255, 0))
	end
end

function NewServerBuffCell:onExit()
	if self._timeScheduler then
		self:getScheduler():unscheduleScriptEntry(self._timeScheduler)
		self._timeScheduler = nil
	end
end

return NewServerBuffCell