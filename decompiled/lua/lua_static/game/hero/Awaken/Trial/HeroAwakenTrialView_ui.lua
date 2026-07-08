----------------------------
-- Author: Elex
-- Date: 2022-01-06 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local HeroAwakenTrialView_ui = class("HeroAwakenTrialView_ui")

--#ui propertys


--#function
function HeroAwakenTrialView_ui:create(owner, viewType, paramTable)
	local ret = HeroAwakenTrialView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroAwakenTrialView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroAwakenTrialView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "683522")
	LabelSmoker:setText(self.m_lblSubTitle1, "683514")
	LabelSmoker:setText(self.m_lblSubTitle2, "683515")
	LabelSmoker:setText(self.m_lblSubTitle3, "683516")
	LabelSmoker:setText(self.m_lblSubTitle4, "683526")
	LabelSmoker:setText(self.m_lblSubTitle5, "683527")
	LabelSmoker:setText(self.m_lblAttackAll, "683680")
	ButtonSmoker:setText(self.m_btnTrail, "683530")
end

function HeroAwakenTrialView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroAwakenTrialView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroAwakenTrialView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function HeroAwakenTrialView_ui:onClickTips2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTips2", pSender, event)
end

function HeroAwakenTrialView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function HeroAwakenTrialView_ui:onClickTrail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTrail", pSender, event)
end

function HeroAwakenTrialView_ui:onClickAttackAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttackAll", pSender, event)
end

function HeroAwakenTrialView_ui:onClickTips(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTips", pSender, event)
end

function HeroAwakenTrialView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function HeroAwakenTrialView_ui:onClickBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlock", pSender, event)
end

function HeroAwakenTrialView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView2", "game.hero.Awaken.Trial.HeroAwakenTrialLevelNode", 0, 10, "HeroAwakenTrialLevelNode")
	TableViewSmoker:createView(self, "m_listTableView3", "game.hero.Awaken.Trial.HeroAwakenTrialLevelNode", 0, 5, "HeroAwakenTrialLevelNode")
	TableViewSmoker:createView(self, "m_listTableView4", "game.hero.Awaken.Trial.HeroAwakenTrialHeroCell", 0, 10, "HeroAwakenTrialHeroCell")
end

function HeroAwakenTrialView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroAwakenTrialView_ui

