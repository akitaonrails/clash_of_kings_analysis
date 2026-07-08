----------------------------
-- Author: Elex
-- Date: 2017-05-16 16:38:03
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
local HeroTowerCleanPopupView_ui = class("HeroTowerCleanPopupView_ui")

--#ui propertys


--#function
function HeroTowerCleanPopupView_ui:create(owner, viewType)
	local ret = HeroTowerCleanPopupView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("HeroTowerCleanPopupView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function HeroTowerCleanPopupView_ui:initLang()
end

function HeroTowerCleanPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroTowerCleanPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroTowerCleanPopupView_ui:onAddTimesClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddTimesClick", pSender, event)
end

function HeroTowerCleanPopupView_ui:onAddChallengeTimes(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddChallengeTimes", pSender, event)
end

function HeroTowerCleanPopupView_ui:onChallengeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChallengeClick", pSender, event)
end

function HeroTowerCleanPopupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_infoList", "game.hero.NewHeroClean.HeroTowerCleanCell", 1, 5, "HeroTowerCleanCell")
end

function HeroTowerCleanPopupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroTowerCleanPopupView_ui

