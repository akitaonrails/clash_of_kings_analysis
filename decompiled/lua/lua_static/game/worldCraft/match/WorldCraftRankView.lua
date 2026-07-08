-- 世界争霸世界榜界面
local WorldCraftRankView = class("WorldCraftRankView",
	function()
		return PopupBaseView:create()
	end
)
WorldCraftRankView.__index = WorldCraftRankView

function WorldCraftRankView:create()
	local view = WorldCraftRankView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
	Drequire("game.worldCraft.match.WorldCraftRankView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function WorldCraftRankView:initView()
	CCLoadSprite:doResourceByCommonIndex(7, true)
	CCLoadSprite:doResourceByCommonIndex(204, true)
	CCLoadSprite:doResourceByCommonIndex(504, true)
	CCLoadSprite:doResourceByCommonIndex(11, true)
		
	self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
	self.m_tab = 0
	self.ui.m_labelTips:setString(getLang("173342", self.ctrl:getRankRefreshTime()))
	self:setViewByState(self.ui.m_layerTab)
    
	return true
end

function WorldCraftRankView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateView, "MsgUpdateWorldCraftRankView")
end

function WorldCraftRankView:onExit()
	unregisterScriptObserver(self, "MsgUpdateWorldCraftRankView")
	self.ctrl:resetRankData()
end

function WorldCraftRankView:updateView()
	self.ui.m_aRankTxt:setString(getLang("690098"))
	if self.ctrl.selfRank ~= -1 then
		self.ui.m_rankValue:setString(self.ctrl.selfRank)
	else
		self.ui.m_rankValue:setString("10000+")
	end
end

function WorldCraftRankView:setViewByState(parent)
	parent:removeAllChildren()
	local view = Drequire("game.worldCraft.match.WorldCraftRankNode"):create(parent:getContentSize(), parent)
	parent:addChild(view)
end

function WorldCraftRankView:onBtnInfo()
	local params = {}
	params.title = getLang("140236")
	params.info = getLang("690100") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

return WorldCraftRankView
