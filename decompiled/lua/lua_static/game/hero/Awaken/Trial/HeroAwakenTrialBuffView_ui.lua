----------------------------
-- Author: Elex
-- Date: 2021-11-11 Thursday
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
local HeroAwakenTrialBuffView_ui = class("HeroAwakenTrialBuffView_ui")

--#ui propertys


--#function
function HeroAwakenTrialBuffView_ui:create(owner, viewType, paramTable)
	local ret = HeroAwakenTrialBuffView_ui.new()
	CustomUtility:LoadUi("HeroAwakenTrialBuffView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroAwakenTrialBuffView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "683515")
end

function HeroAwakenTrialBuffView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroAwakenTrialBuffView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroAwakenTrialBuffView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HeroAwakenTrialBuffView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.hero.Awaken.Trial.HeroAwakenTrialLevelNode", 0, 5, "HeroAwakenTrialLevelNode")
end

function HeroAwakenTrialBuffView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroAwakenTrialBuffView_ui

