--[[ 
	英雄多卡池招募：概率类
	2021.5.11	Awen
 ]]
local HeroRecruitRateDialog = class("HeroRecruitRateDialog", function() return PopupBaseView:create() end)
HeroRecruitRateDialog.__index = HeroRecruitRateDialog

function HeroRecruitRateDialog.create(groupName, dataId)
	local view = HeroRecruitRateDialog.new()
	Drequire("game.hero.recruit.HeroRecruitRateDialog_ui"):create(view, 0)

	view:initView(groupName, dataId)
	return view
end

function HeroRecruitRateDialog:initView(groupName, dataId)
	registerTouchHandler(self)
	
	local title = CCCommonUtilsForLua:call("getPropByIdGroup",groupName,dataId,"title")
	self.ui.m_labelTitle:setString(_lang(title))

	local rate = CCCommonUtilsForLua:call("getPropByIdGroup",groupName,dataId,"rate")
	local rateList = string.split(rate or "", "|")
	local dh = -50
	local h = 137
	for i,v in ipairs(rateList or {}) do
		local kv = string.split(v or "", ";")
		local dialogId = kv[1] or ""
		local rateValue = atoi(kv[2])
		if rateValue > 0 then
			self.ui["m_rate" .. i]:setString(rateValue.."%")
			self.ui["m_name" .. i]:setString(_lang(dialogId))
			self.ui["m_Node" .. i]:setPositionY(h)
			h = h + dh
		else
			self.ui["m_Node" .. i]:setVisible(false)
		end
	end
end

-------------------------------------------------------------- 
function HeroRecruitRateDialog:onTouchBegan(x, y)
	self.touchX = x
	self.touchY = y
	return not isTouchInsideVis(self.ui.m_sprBg, x, y)
end

function HeroRecruitRateDialog:onTouchMoved(x, y)
end

function HeroRecruitRateDialog:onTouchEnded(x, y)
	if not isTouchInsideVis(self.ui.m_sprBg, x, y) and not isTouchInsideVis(self.ui.m_sprBg, self.touchX, self.touchY) then
		self:closeSelf()
	end
end

return HeroRecruitRateDialog