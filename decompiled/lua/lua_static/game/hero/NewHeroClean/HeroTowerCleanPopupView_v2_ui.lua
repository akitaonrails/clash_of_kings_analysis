----------------------------
-- Author: Elex
-- Date: 2018-06-14 Thursday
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
local HeroTowerCleanPopupView_v2_ui = class("HeroTowerCleanPopupView_v2_ui")

--#ui propertys


--#function
function HeroTowerCleanPopupView_v2_ui:create(owner, viewType, paramTable)
	local ret = HeroTowerCleanPopupView_v2_ui.new()
	CustomUtility:LoadUi("HeroTowerCleanPopupView_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroTowerCleanPopupView_v2_ui:initLang()
end

function HeroTowerCleanPopupView_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroTowerCleanPopupView_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroTowerCleanPopupView_v2_ui:onChallengeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChallengeClick", pSender, event)
end

function HeroTowerCleanPopupView_v2_ui:onGetBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetBtnClick", pSender, event)
end

function HeroTowerCleanPopupView_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_infoList", "game.hero.NewHeroClean.HeroTowerCleanCell_v2", 1, 3, "HeroTowerCleanCell_v2")
end

function HeroTowerCleanPopupView_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroTowerCleanPopupView_v2_ui

