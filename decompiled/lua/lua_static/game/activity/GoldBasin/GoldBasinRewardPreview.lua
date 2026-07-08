-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-28 16:18:36
local GoldBasinRewardPreview = class("GoldBasinRewardPreview", function()
    return PopupBaseView:create()
end)

function GoldBasinRewardPreview:ctor()
end
   

function GoldBasinRewardPreview:create(data,mgrIns)
    local view = GoldBasinRewardPreview.new()
    view.m_mgrIns = mgrIns or require("game.activity.GoldBasin.GoldBasinController").getInstance()
    Drequire("game.activity.GoldBasin.GoldBasinRewardPreview_ui"):create(view, 0)
    if view:initView(data) then return view end
end

function GoldBasinRewardPreview:onEnter()
	self:setTitleName(getLang("660042"))
end

function GoldBasinRewardPreview:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function GoldBasinRewardPreview:onExit()
  
end

function GoldBasinRewardPreview:initView(data)
	self.m_data = data
	self.m_contentRootNames = {
		"game.activity.GoldBasin.BasinRewardPreview",
		"game.activity.GoldBasin.NaFuRewardPreviewe",
	}
	self.m_contentRoots = {}

	local contentNodes = {}
	local content_key = "m_content"
	for i=1,2 do
		table.insert(contentNodes,self.ui[content_key .. i])
	end
	self.m_contentRootParent = contentNodes

	self:onSwitch1Click()

	local btns = {
		{self.ui.m_switchBtn1,"176891"},
		{self.ui.m_switchBtn2,"176890"},
	}

	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

    return true
end

function GoldBasinRewardPreview:onSwitch1Click(pSender, event)
	self.ui.m_switchBtn1:setEnabled(false)
    self.ui.m_switchBtn2:setEnabled(true)
    self:toggleIdx(1)
end

function GoldBasinRewardPreview:onSwitch2Click(pSender, event)
	self.ui.m_switchBtn1:setEnabled(true)
    self.ui.m_switchBtn2:setEnabled(false)
    self:toggleIdx(2)
end

function GoldBasinRewardPreview:toggleIdx( switchIdx )
	for i,v in ipairs(self.m_contentRootParent) do
		v:setVisible(switchIdx == i)
	end

	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then

		local tData = switchIdx == 2 and self.m_data.goodsArray or self.m_data.luckyNum2Percent
		content_node = Drequire(self.m_contentRootNames[switchIdx]):create(tData)
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentRootParent[switchIdx]:addChild(content_node)
	end
end

function GoldBasinRewardPreview:onRateHelp(pSender, event)
	self.m_mgrIns:showRateHelp()
end

return GoldBasinRewardPreview